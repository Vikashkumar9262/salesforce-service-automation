public with sharing class ServiceCaseController {
    @AuraEnabled(cacheable=true)
    public static List<Case> recentCases() {
        return [SELECT Id, CaseNumber, Subject, Status, Priority, SLA_Due__c, Escalated__c
                FROM Case WITH USER_MODE ORDER BY CreatedDate DESC LIMIT 50];
    }
    @AuraEnabled(cacheable=true)
    public static List<Case> searchCases(String keyword) {
        if (String.isBlank(keyword) || keyword.trim().length() < 2) return new List<Case>();
        String term = keyword.trim();
        List<List<SObject>> results = [FIND :term IN ALL FIELDS RETURNING Case(Id, CaseNumber, Subject, Status, Priority, SLA_Due__c, Escalated__c LIMIT 50) WITH USER_MODE];
        return (List<Case>) results[0];
    }
}
