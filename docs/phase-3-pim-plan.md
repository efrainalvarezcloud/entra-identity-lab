# Phase 3 plan: Privileged Identity Management (PIM)

Goal: no one holds standing admin rights for daily work. Admin roles are eligible, activated just in time, time-limited, justified, protected by MFA and, for the most powerful role, approved by a second person.

## Who gets what

| Account | Role | Assignment type | Why |
| --- | --- | --- | --- |
| ops-recovery-01, ops-recovery-02 | Global Administrator | Permanent active (unchanged) | Emergency access must work even if PIM, approvals or MFA fail. This is what prevents a PIM lockout |
| labadmin | Global Administrator | Eligible | Daily admin account. Activates only when needed |
| Jordan Reyes | Helpdesk Administrator | Eligible | Lower-risk role, lighter activation rules |
| Priya Shah | User Administrator | Eligible | Same |

## Role settings

| Setting | Global Administrator | Helpdesk and User Administrator |
| --- | --- | --- |
| Activation maximum duration | 2 hours | 4 hours |
| On activation, require | MFA | MFA |
| Require justification | Yes | Yes |
| Require approval | Yes. Approvers: Marcus Lee and Priya Shah (two, for redundancy) | No |
| Eligible assignment expires | After 1 year | After 1 year |
| Permanent active assignment | Allowed, for break-glass only | Not needed |

## Order of operations

1. Configure Global Administrator role settings (approval, MFA, justification, 2 hours).
2. Add labadmin as eligible for Global Administrator.
3. Remove labadmin's active Global Administrator assignment. Break-glass accounts stay active.
4. As labadmin: request activation with MFA and a justification. Status: pending approval.
5. As Marcus Lee: approve the request.
6. As labadmin: confirm the role is active and expires in 2 hours. Capture the audit log entries.
7. Repeat steps 1 to 3 for Helpdesk Administrator (Jordan) and User Administrator (Priya), without approval.
8. Review PIM alerts.
9. Try an access review of Global Administrator. If licensing blocks it, record that.

## Knock-on effect: the access review agent

The agent reads active role assignments only. Once labadmin is eligible, the agent will show 2 Global Administrators, not 3, and won't see eligible assignments at all. Next agent update: also read eligible assignments (roleEligibilitySchedules) and report them separately.

## Evidence to capture

- Role settings for Global Administrator
- Pending request, approval, then active assignment with end time
- Audit log entries for the request, approval and activation
- Agent report before and after
