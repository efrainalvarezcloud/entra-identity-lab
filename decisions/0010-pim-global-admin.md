# 0010 PIM: just-in-time Global Administrator

Status: Global Administrator done for the lab admin. Helpdesk and User Administrator followed in 0011.

Problem: The lab admin held Global Administrator 24/7. A stolen session or token from that account would have full control of the tenant at any time.
Choice: Global Administrator is eligible, not active, for the lab admin. Activation requires MFA and a justification, and is approved by a second person. It lasts at most 2 hours, then switches itself off.
  - Approvers: the IT Manager and the systems administrator test users. Two, so one being unavailable doesn't block urgent work, as Microsoft recommends.
  - Eligibility expires after 1 year, which forces a yearly decision about whether it's still needed.
  - The two break-glass accounts stay permanent active Global Administrators. Microsoft warns that a tenant is locked out if every Global Admin and Privileged Role Admin is eligible only, approval is required, and no approver is available. The break-glass accounts are the way out of that.
What broke:
  - The approver couldn't find the request at first. It was being looked for in the My Access portal's Approvals, which is for entitlement management access packages. PIM role approvals live under Privileged Identity Management > Approve requests.
  - No approval email arrived. Approvers are normally notified by email with a direct link, but the test approver has no mailbox (no Exchange license), so the portal is the only way. A real deployment needs approvers with working mailboxes, or requests can expire unseen after 24 hours.
Rollback: PIM > Microsoft Entra roles > Global Administrator > Assignments > add the lab admin as Active. Or sign in with a break-glass account.
Result:
  - Confirmed: the lab admin activated Global Administrator through PIM. My roles > Active assignments showed it as Activated, with an end time.
  - Confirmed by the agent's run on 2026-12-17: the lab admin was "PIM activated" until 17:09 and eligible until 2027-12-17. The two break-glass accounts were Permanent. Standing Global Admins: 2, within the limit.
  - The same run flagged two permanent lower-tier roles (Helpdesk Administrator, User Administrator) to move into PIM. That's the next step.
  - Confirmed on 2026-12-18: the lab admin requested Global Administrator, and the IT Manager approver approved it in the Entra admin center (ID Governance > Privileged Identity Management > Approve requests). The role then activated for a limited time.
Knock-on change: The access review agent read active assignments only, so an eligible-only admin would have been invisible to it. The agent now also reads PIM eligibility schedules and the active schedule instances. That lets it tell permanent, time-bound and PIM-activated access apart. No new permission was needed: RoleManagement.Read.Directory is an accepted application permission for both. Its rule changed from "at most 3 Global Admins" to "at most 2 standing (permanent) Global Admins, break-glass only."
