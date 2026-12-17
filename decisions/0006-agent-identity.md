# 0006 AI agent identity

Status: Working. First access review produced.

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
Lesson: Least privilege is found by testing. The first permission set was too narrow to do the job, and the failure was visible in the output, not silent.
