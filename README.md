# Salesforce CRM – Client Management & Service Automation Platform

A Salesforce-native CRM portfolio project designed to automate client service management, SLA tracking, case prioritization and operational reporting.

## Project Highlights

- 100% org-wide Apex code coverage in the development organization.
- All 3 Apex unit tests passed.
- Bulk processing validated with 200 Case records.
- Three deployed and active Salesforce Flows.
- Secure SOQL and SOSL queries using USER_MODE.
- Interactive Lightning Web Component dashboard.
- Automated SLA calculation and high-priority follow-up tasks.

## Technology Stack

Salesforce Developer Edition, Apex, Apex Triggers, Lightning Web Components (LWC), Salesforce Flow, SOQL, SOSL, Salesforce DX, JavaScript, XML, Salesforce CLI, VS Code and Git.

## Key Features

### Salesforce Administration
- Standard Account, Contact and Case objects.
- Custom fields and validation rules.
- Permission sets and field-level security.
- Lightning App Page and custom navigation tab.

### Apex Development
- Bulk-safe Apex triggers.
- Automated SLA deadline calculation.
- Secure Apex controllers.
- SOQL and SOSL record retrieval.
- Apex unit testing and governor limit optimization.

### Business Process Automation
- Record-triggered Flow for high-priority Case follow-up tasks.
- Schedule-triggered Flow for daily SLA escalation.
- Screen Flow for creating client service requests.
- Automated integration between Flows, Apex triggers and Salesforce records.

### SLA Policies

| Priority | SLA |
|---|---|
| High | 4 hours |
| Medium | 24 hours |
| Low | 48 hours |

### Analytics and User Interface
- Lightning Web Component Case Dashboard.
- Case search and SLA monitoring.
- Salesforce Reports and operational dashboards configured in the development organization.

### Agentforce
- Experimental Service CRM AI Assistant configuration.
- Customer verification and read-only service assistance design.
- Functional testing and activation pending.

## Testing Results

| Component | Apex Coverage |
|---|---|
| ServiceCaseController | 100% |
| ServiceSla | 100% |
| ServiceSlaTrigger | 100% |

- Tests passed: 3/3
- Test failures: 0
- Latest test execution time: 3.59 seconds
- Org-wide Apex coverage: 100%

## Installation

Prerequisites: Salesforce Developer Edition, Salesforce CLI, VS Code and Git.

```powershell
git clone https://github.com/Vikashkumar9262/salesforce-service-automation.git
cd salesforce-service-automation

sf org login web --alias crm-dev --set-default

sf project deploy start --source-dir force-app --target-org crm-dev --test-level RunLocalTests --wait 30

sf org assign permset --name Service_CRM_User --target-org crm-dev

sf apex run test --class-names ServiceAutomationTest --target-org crm-dev --code-coverage --result-format human --wait 20

sf apex run --file scripts/apex/seed.apex --target-org crm-dev

sf org open --target-org crm-dev
```

Run the seed script only once in a dedicated development organization. Standard Case statuses and priorities must match the project configuration. Adjust the scheduled Flow's start date before deployment if necessary.

## Project Status and Limitations

The core application has been successfully deployed and tested in Salesforce Developer Edition. Screen Flow integration and automatic Task creation have been verified.

Scheduled escalation execution testing and Agentforce functional validation remain pending. Reports and Agentforce configuration are not currently included as deployable repository metadata.

This is a portfolio implementation using synthetic data, not a production-certified Salesforce solution. SLA deadlines use calendar hours rather than Salesforce Entitlements.

## Author

Vikash Kumar

GitHub: https://github.com/Vikashkumar9262