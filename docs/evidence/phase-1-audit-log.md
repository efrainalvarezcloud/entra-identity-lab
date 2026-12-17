# Phase 1 audit log review

Source: Microsoft Entra admin center > Monitoring & health > Audit logs. Times are local to the lab session. No IDs or domains recorded.

| Time | Activity | Result | Meaning |
| --- | --- | --- | --- |
| 17:16–17:19 | CreateBulkJob, then 24 × Add user | Failure: WeakPasswordException | Three bulk uploads rejected: the initial password failed Entra's complexity rules |
| 17:23 | CreateBulkJob, then 8 × Add user | Success | Bulk create worked after a compliant password |
| 17:28–17:30 | 6 × Add group, 12 × Add member to group | Success | Six security groups created with members |
| 17:30 | 2 × Add member to role | Success | Helpdesk Administrator and User Administrator assigned |
| 17:34 | Add user, Add member to role | Success | Second break-glass account created as Global Administrator |
| 17:35 | Add service principal (mixed) | Success and SpnValidationException | Appeared during the new account's first sign-in. Likely Microsoft first-party app provisioning. To confirm: check "Initiated by" and "Target" |
| 17:35 | Reset user password, Update StsRefreshTokenValidFrom | Success | Forced password change at first sign-in, which also revokes older sessions |

## What this review caught

Member counts per group were 3, 2, 3, 1, 1, 2. SG-BreakGlass should have had 2 members. It was created before the second emergency account existed. Fixed by adding that account to the group.
