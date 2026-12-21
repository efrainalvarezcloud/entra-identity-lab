# 0006 AI agent identity

Status: Working. Least-privilege guardrail tested on 2026-12-21.

Problem: The lab's AI agent needs its own identity. It must not borrow a person's account, must have the least access that works, and must have a named human responsible for it.
Options considered:
  - Microsoft Entra Agent ID through Agent 365. The Microsoft 365 admin center's Agent 365 page showed governance features such as "Agents at risk" locked with "Unlock with Agent 365." Agent 365 is listed at $15 per user per month. Not used.
  - App registration with a service principal. Free on the Entra ID Free tier. Chosen.
Choice: App registration "agent-access-review-helper".
  - Single tenant, no redirect URI. The agent runs unattended and never signs in as a user.
  - Owners: the lab admin (technical owner) and the IT Manager test user (business sponsor).
  - One Microsoft Graph application permission: RoleManagement.Read.Directory, read-only. The default User.Read delegated permission is removed.
  - Credential: a certificate, not a client secret. The private key stays in the Windows certificate store, marked non-exportable. Only the public key is uploaded. Valid 6 months, which forces rotation.
  - Language: PowerShell, not Python. The private key is non-exportable, so Python's Microsoft libraries, which expect a key file, can't use it. Graph PowerShell signs in straight from the Windows certificate store by thumbprint. Kept the stronger key protection and chose the language to fit it.
  - Config (client ID, tenant ID, thumbprint) lives in agent/agent.config.json, which Git ignores.
  - Sign-in log access (AuditLog.Read.All) is deferred until the agent needs it and the tenant has P1 or P2.
What broke: The first successful run read all 6 role assignments, but every name came back blank. RoleManagement.Read.Directory shows that a user holds a role, not who the user is. The blank names also caused a false finding ("'' holds 6 roles"), a bug in the agent's grouping logic.
Fix: Added User.ReadBasic.All, the narrowest permission that exposes display names (basic profile fields only, not full profiles). It worked, so the broader User.Read.All was never needed. Fixed the grouping bug, and the agent now reports unreadable names as a finding instead of hiding them.
Rollback: Delete the app registration, which also removes its service principal and consent. Remove the certificate from the Windows certificate store.
Result: Agent signs in with its certificate (AppOnly), passes its permission self-check with exactly two read-only permissions, names all 6 role holders, and logs every step. Its first review flagged 4 Global Administrators against a lab limit of 3. The fourth is the personal account that created the tenant (see 0007).
Guardrail test (2026-12-21): simulated permission creep to check that the agent stops itself.
  1. Added the Microsoft Graph application permission User.Read.All (full user profiles) and granted admin consent.
  2. Ran the agent. It refused: "Agent holds permissions beyond its allow-list: User.Read.All. Refusing to run."
  3. The refusal was logged: action "permission-check", result "refused", detail "Unexpected: User.Read.All" (2026-12-21T22:39:59Z).
  4. Revoked the consent and removed the permission. The next run completed normally, with no findings (`agent/reports/access-review-2026-12-21.md`).
  Note: removing a permission from the app registration doesn't revoke consent already granted. Revoke the consent as well, or the app keeps the access.
  Limit: the check runs inside the agent, so it protects against configuration creep, not against someone who can edit the script. Controlling who can grant permissions (PIM on admin roles) is the control on that side.
AI summary (2026-12-21): added with a local model (Ollama, llama3.2:3b on CPU), so role holder names never leave the PC.
  - What broke: the model crashed on the GPU ("CUDA error: device kernel image is invalid"), and because the call wasn't handled, the whole review stopped without writing a report. Fixed by running the model on CPU, and by making the summary optional in code: a failed call is logged and the rule-based report is still written.
  - The first summary's three recommendations were all wrong for this tenant (checked against the tables):
      - Called the lab admin's Global Administrator and Global Reader "duplicates". They're separate, time-limited PIM activations for different tasks; having the reader role is what reduces use of Global Administrator.
      - Questioned why the two recovery accounts are permanent. They're the break-glass accounts, permanent by design (0003). The model was never told that.
      - Questioned whether Helpdesk Administrator suits Jordan Reyes. Jordan's role is eligible, not active, and the model was given no job titles to judge it.
  - Conclusion: the rule-based findings are the source of truth. The summary is labelled unverified, a person decides, and the agent has no write access, so a wrong recommendation can't change anything. A better summary would need the context sent with the data (which accounts are break-glass, what eligible means).
Lesson: Least privilege is found by testing. The first permission set was too narrow to do the job, and the failure was visible in the output, not silent.
