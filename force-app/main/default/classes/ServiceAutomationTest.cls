@IsTest
private class ServiceAutomationTest {

    private static String cachedOpenStatus;

    // Cache Case Status to avoid SOQL governor limits.
    private static String openStatus() {

        if (cachedOpenStatus == null) {

            cachedOpenStatus = [
                SELECT ApiName
                FROM CaseStatus
                WHERE IsClosed = false
                ORDER BY SortOrder
                LIMIT 1
            ].ApiName;
        }

        return cachedOpenStatus;
    }

    // Generate sample Case records.
    private static Case sample(String priority) {

        return new Case(
            Subject = 'Demo service request',
            Status = openStatus(),
            Origin = 'Phone',
            Priority = priority,
            Service_Category__c = 'Support'
        );
    }

    // TEST 1: SLA calculation and priority changes.
    @IsTest
    static void slaAndPriorityChange() {

        Case c = sample('High');

        Datetime start = System.now();

        insert c;

        c = [
            SELECT Id, Priority, Subject, SLA_Due__c
            FROM Case
            WHERE Id = :c.Id
        ];

        System.assert(
            c.SLA_Due__c >= start.addHours(4).addSeconds(-2),
            'High priority case must have a four-hour SLA.'
        );

        System.assert(
            c.SLA_Due__c <= System.now().addHours(4).addSeconds(2),
            'SLA deadline must be within the expected range.'
        );

        Datetime previousDue = c.SLA_Due__c;

        // Subject update must not reset SLA.
        c.Subject = 'Updated';

        update c;

        c = [
            SELECT Id, Priority, SLA_Due__c
            FROM Case
            WHERE Id = :c.Id
        ];

        System.assertEquals(
            previousDue,
            c.SLA_Due__c,
            'Subject updates must not reset the SLA.'
        );

        // Priority change must recalculate SLA.
        c.Priority = 'Low';

        update c;

        c = [
            SELECT SLA_Due__c
            FROM Case
            WHERE Id = :c.Id
        ];

        System.assert(
            c.SLA_Due__c > previousDue,
            'Low priority must have a longer SLA.'
        );
    }

    // TEST 2: Bulk processing, permissions, SOQL and SOSL.
    @IsTest
    static void bulkInsertAndRead() {

        // Retrieve current test user.
        User testUser = [
            SELECT Id
            FROM User
            WHERE Id = :UserInfo.getUserId()
        ];

        // Retrieve project permission set.
        PermissionSet crmPermission = [
            SELECT Id
            FROM PermissionSet
            WHERE Name = 'Service_CRM_User'
            LIMIT 1
        ];

        // Check existing permission set assignment.
        List<PermissionSetAssignment> assignments = [
            SELECT Id
            FROM PermissionSetAssignment
            WHERE AssigneeId = :testUser.Id
            AND PermissionSetId = :crmPermission.Id
        ];

        // Assign permission set when required.
        if (assignments.isEmpty()) {

            insert new PermissionSetAssignment(
                AssigneeId = testUser.Id,
                PermissionSetId = crmPermission.Id
            );
        }

        // Run under authorized user context.
        System.runAs(testUser) {

            // Correct field-level security checks.
            Map<String, Schema.SObjectField> caseFields =
                Schema.SObjectType.Case.fields.getMap();

            System.assert(
                caseFields.get('SLA_Due__c')
                    .getDescribe().isAccessible(),
                'Test user must have read access to SLA_Due__c.'
            );

            System.assert(
                caseFields.get('Service_Category__c')
                    .getDescribe().isAccessible(),
                'Test user must have access to Service_Category__c.'
            );

            System.assert(
                caseFields.get('Escalated__c')
                    .getDescribe().isAccessible(),
                'Test user must have access to Escalated__c.'
            );

            List<Case> cases = new List<Case>();

            // Create 200 records to test bulkification.
            for (Integer i = 0; i < 200; i++) {

                cases.add(sample('Medium'));
            }

            Test.startTest();

            insert cases;

            Set<Id> ids =
                new Map<Id, Case>(cases).keySet();

            // Verify SLA calculation for all records.
            Integer validCases = [
                SELECT COUNT()
                FROM Case
                WHERE Id IN :ids
                AND SLA_Due__c != null
            ];

            System.assertEquals(
                200,
                validCases,
                'All 200 cases must have an SLA deadline.'
            );

            // Test SOQL-based dashboard.
            System.assertEquals(
                50,
                ServiceCaseController.recentCases().size(),
                'Dashboard must return 50 recent cases.'
            );

            // Configure predictable SOSL results.
            Test.setFixedSearchResults(
                new List<Id>{cases[0].Id}
            );

            // Test SOSL-based search.
            System.assertEquals(
                1,
                ServiceCaseController.searchCases('Demo').size(),
                'Search must return the matching case.'
            );

            // Test empty search input.
            System.assertEquals(
                0,
                ServiceCaseController.searchCases('').size(),
                'Empty search must return no results.'
            );

            Test.stopTest();
        }
    }

    // TEST 3: Case closure validation rule.
    @IsTest
    static void closingRequiresCategory() {

        Case c = sample('Medium');

        // Remove service category.
        c.Service_Category__c = null;

        insert c;

        // Attempt to close case without category.
        c.Status = 'Closed';

        Test.startTest();

        Database.SaveResult result =
            Database.update(c, false);

        System.assertEquals(
            false,
            result.isSuccess(),
            'Closing a case without a category must fail.'
        );

        System.assertEquals(
            StatusCode.FIELD_CUSTOM_VALIDATION_EXCEPTION,
            result.getErrors()[0].getStatusCode(),
            'Validation rule must reject the update.'
        );

        // Add valid category and close case.
        c.Service_Category__c = 'Support';

        update c;

        Test.stopTest();

        // Verify successful closure.
        Case closedCase = [
            SELECT Id, IsClosed, Service_Category__c
            FROM Case
            WHERE Id = :c.Id
        ];

        System.assertEquals(
            true,
            closedCase.IsClosed,
            'Case must close successfully.'
        );

        System.assertEquals(
            'Support',
            closedCase.Service_Category__c
        );
    }
}