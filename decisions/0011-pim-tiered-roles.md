# 0011 PIM for lower-tier admin roles (tiering)

Status: Done. Verified by the access review agent on 2026-12-18.

Problem: After 0010, the agent flagged that the helpdesk technician (Helpdesk Administrator) and the systems administrator (User Administrator) still held their roles permanently.
Choice: Both roles are eligible through PIM, with lighter rules than Global Administrator:
  - Activation: up to 4 hours, MFA required, justification required, no approval.
  - Eligibility ends after 1 year, so whether each person still needs the role gets decided every year. Unticked "Permanently eligible" when assigning, and set the role setting to expire eligible assignments after 1 year.
  - Permanent active assignments removed.
Why lighter rules (tiering): these roles reset passwords and manage users but can't change security policy or other admins. Requiring a second person's approval for every helpdesk task would slow routine work with little security gain. Global Administrator keeps the approval step.
What broke:
  - The assignment screen defaulted to "Permanently eligible" because the role settings still allowed it. Fixed per assignment, and set in role settings so it can't recur.
  - Drift found on 2026-12-19 by the Phase 6 export (`scripts/Export-PimSettings.ps1`): Helpdesk Administrator and User Administrator required MFA on activation but not a justification, although this record said both did. Fixed in PIM role settings and confirmed by a second export. The commit history shows the drift and the fix as separate commits. Lesson: a decision record says what was intended; only an export of the live settings proves it.
Rollback: PIM > Microsoft Entra roles > the role > Assignments > add the user as Active, then remove the eligible assignment.
Result: Agent run on 2026-12-18:
  - Active: the two break-glass accounts (Permanent), and the lab admin's Global Administrator (PIM activated, time-limited).
  - Eligible: Global Administrator (lab admin), Helpdesk Administrator (helpdesk technician), User Administrator (systems administrator), each ending in about a year.
  - Standing Global Administrators: 2, the limit. Findings: none.
Outcome: Zero standing privilege for every account except emergency access. Live settings now match this record: both roles require MFA and a justification, up to 4 hours, no approval.
