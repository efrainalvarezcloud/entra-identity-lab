# Lab inventory

Made-up identities only. No domains, IDs or passwords are stored here.

## Accounts

| Account | Type | Role | Notes |
| --- | --- | --- | --- |
| Efrain Alvarez (personal account) | Tenant creator, billing owner | No Entra directory role (Global Administrator removed, see decision 0007) | Owns the Azure subscription and billing |
| labadmin | Cloud-only admin | Global Administrator, eligible through PIM (approval required, 2 hours). Global Reader, eligible through PIM (no approval, 4 hours) | Admin work only from the compliant VM (CA004). Global Reader for read-only work and exports |
| ops-recovery-01 | Emergency access | Global Administrator, permanent | Excluded from Conditional Access |
| ops-recovery-02 | Emergency access | Global Administrator, permanent | Excluded from Conditional Access |

## Test users

| User | Job title | Department | Planned role or purpose |
| --- | --- | --- | --- |
| Jordan Reyes | IT Helpdesk Technician | IT | Helpdesk Administrator, eligible through PIM |
| Priya Shah | Systems Administrator | IT | User Administrator, eligible through PIM; PIM approver |
| Marcus Lee | IT Manager | IT | PIM approver for Global Administrator; agent business sponsor |
| Dana Brooks | HR Manager | HR | Conditional Access pilot |
| Luis Ortega | HR Specialist | HR | Standard user |
| Kayla Nguyen | Sales Director | Sales | Conditional Access pilot |
| Omar Haddad | Account Executive | Sales | Standard user |
| Erin Walsh | Sales Associate | Sales | Standard user |

## Groups

| Group | Members | Purpose |
| --- | --- | --- |
| SG-IT | Jordan, Priya, Marcus | IT staff |
| SG-HR | Dana, Luis | HR staff |
| SG-Sales | Kayla, Omar, Erin | Sales staff |
| SG-Lab-Admins | labadmin | Target for admin-only policies |
| SG-BreakGlass | ops-recovery-01, ops-recovery-02 | Excluded from every Conditional Access policy |
| SG-CA-Pilot | Dana, Kayla | First target for each new policy |
| SG-Intune-Pilot | labadmin, Priya | Intune licensing, auto-enrollment and device policies |
