# 0018 Privileged reads and scripts run from the PAW, with Global Reader

Status: Done. First run on 2026-12-19.

Problem: After CA004, the lab admin's only eligible role was Global Administrator, so even reading PIM settings meant activating the most powerful role, and doing it from the VM. Running read-only exports from the host with a reader role would have been easier, but Global Reader can see every Conditional Access policy (including its exclusions), every PIM setting and every role holder. To an attacker that's a map of the defenses.
Choice: work the way a production tenant would.
  - Global Reader added as an eligible role for the lab admin. PIM settings: up to 4 hours, MFA and justification required, no approval. Eligible for 1 year, no permanent eligible or active assignments.
  - Global Reader added to CA002 (MFA for admins) and CA004 (compliant device for admins). Reading privileged configuration counts as privileged work, so it happens on the PAW too. CA004 then covered 15 roles (16 from 2026-12-21, see 0016).
  - The VM is now the admin workstation for scripts as well as the portal. Set up in user scope: Git, the Microsoft.Graph.Authentication module, execution policy RemoteSigned for the current user (Windows 11 blocks scripts by default), and a clone of this repo.
  - Global Administrator is deactivated when not needed. Exports use Global Reader, the least-privileged role Microsoft lists for reading PIM settings. Changing PIM settings still needs Global Administrator (or Privileged Role Administrator).
  - Considered and rejected: Global Reader from the unmanaged host. A convenience exception, not production practice.
  - Production pattern noted for later: recurring exports usually run unattended under a dedicated app identity with a certificate, not a person.
What broke:
  - Git hooks aren't copied by `git clone`, so the VM's copy had no redaction check until the pre-push hook was recreated there. Every clone needs the hook.
  - CA002 was meant to get Global Reader at the same time as CA004, but the first re-export showed it still at 14 roles. It was reported fixed, but the next exports failed with 403, so nothing verified it, and the first successful export (2026-12-21) still showed it missing. Added again, saved, and confirmed by a further export. A change isn't done until an export shows it.
  - The Conditional Access export returned 403 "Your account does not have access" with Global Reader active. Decoding the access token showed why: it was issued at 06:56, before Global Reader was activated at about 07:01, and its role list (the `wids` claim) held only the default user role. Windows' sign-in broker (WAM) kept handing PowerShell that cached token, and disconnecting didn't force a new one. The Conditional Access API checks the roles in the token, so it refused. A PIM activation only reaches a token issued after it, which happens once the old token expires (60 to 90 minutes) or after a fresh sign-in.
  - Lesson: activate the role first, then start the session. When a just-activated role is refused, check the token's issue time and roles before changing permissions.
Rollback: Remove Global Reader from CA002 and CA004 and remove the eligible assignment in PIM.
Result: Export-PimSettings.ps1 ran in the VM with Global Reader active, pushed through the pre-push redaction check ("Clean"), and found real drift in the PIM settings (see 0011).
