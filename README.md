# Salesforce Service CRM

Portfolio MVP for consulting service management. Standard Account, Contact, Opportunity and Case records; Case SLA timestamp, validation rule, bulk-safe trigger, SOQL/SOSL controller with user-mode security, Lightning Web Component and permission set. The Flow, app, record types, layouts, reports, import and optional Agentforce are manual configuration exercises described in `docs/admin-setup.md`.

## Quick start (Windows PowerShell)

Install Salesforce CLI and VS Code Salesforce Extension Pack. Sign up for a separate Developer Edition org. Standard default Case priorities High/Medium/Low and origin Phone are assumed. Verify those values before deployment; customize tests and policy if needed. API version 64.0 is intentionally pinned.

```powershell
sf --version
sf org login web --alias crm-dev --set-default
sf org list
sf project deploy start --source-dir force-app --target-org crm-dev --wait 30
sf org assign permset --name Service_CRM_User --target-org crm-dev
sf apex run test --class-names ServiceAutomationTest --target-org crm-dev --code-coverage --result-format human --wait 20
sf apex run --file scripts/apex/seed.apex --target-org crm-dev
sf org open --target-org crm-dev
```

Follow `docs/admin-setup.md` for UI configuration and testing. Seed is not idempotent; run once. Use only synthetic data. Never commit auth files, tokens or real client records.

## Scope and status

Source starter generated outside a Salesforce org. XML and file structure can be checked locally; Apex compilation, metadata deployment, permission behavior, LWC rendering and tests must be validated in your org. No claims of successful deployment or Agentforce completion yet. SLA is calendar-hours, not Salesforce Entitlements. No production use intended. Standard profile and org configuration can affect behavior; permission set adds access but does not restrict existing grants.
