# Agent sponsor and ownership

| Item | Value |
| --- | --- |
| Agent | agent-access-review-helper |
| Purpose | Reports who holds Entra admin roles, so a human can review them. Read-only. |
| Business sponsor | IT Manager (test user) |
| Technical owner | Lab admin |
| Identity type | App registration with service principal (Agent 365 not licensed) |
| Permissions | Microsoft Graph application permissions: RoleManagement.Read.Directory, User.ReadBasic.All (both read-only) |
| Credential | Certificate, non-exportable private key, 6-month expiry |
| Review | Every 90 days: confirm the agent is still needed, its permissions are still the minimum, and its logs show only expected activity |
| Kill switch | Disable the service principal in Enterprise apps, or delete the certificate from Certificates & secrets |

## What the agent may never do

- Hold write permissions of any kind
- Hold a directory role such as Global Administrator
- Use a client secret instead of a certificate
- Run without a named, current sponsor
