# Lab walkthrough: what was built, why, how, and how it was proven

This is the plain-language guide to the lab. Part 1 covers each phase: what "done" means, what was built, why, how, and the evidence. Part 2 explains every script in the repo. Decision records in `decisions/` hold the detail and the failures.

## Status at a glance

| Phase | Status | Done when |
| --- | --- | --- |
| 1. Entra basics | Done | Users, groups, least-privilege roles, two emergency accounts and MFA exist, with evidence in the audit log |
| 2. Conditional Access | Done | Baseline policies On, break-glass proven excluded, risk policies in report-only, exported as code |
| 3. PIM | Done | No one holds standing admin rights except the emergency accounts. Activation proven with approval |
| 4. Intune | Done | A Windows VM is enrolled and compliant, BitLocker on, CA004 tested |
| 5. AI agent | Done | Own identity, least privilege, tested guardrail, logging, sponsor and an optional local AI summary |
| 6. Export as code | Done | Conditional Access and PIM settings exported and matching the decision records |

---

# Part 1: Phases

## Phase 1: Entra basics (done)

**Goal:** a realistic, safe starting point. Separate tenant, real-looking users, access granted through groups, and no one using more power than they need.

**What was built**
- A separate lab tenant from an Azure free account (decision 0001).
- A cloud-only admin account for daily work (0002).
- Two emergency access ("break-glass") accounts with non-obvious names and long passwords (0003).
- 8 test users created in bulk from a CSV (0004).
- 6 security groups with an `SG-` naming convention, plus least-privilege roles: Helpdesk Administrator and User Administrator instead of Global Administrator (0005).
- The tenant creator's personal account downgraded from Global Administrator (0007).

**Why it matters:** this is the identity foundation every company needs. Emergency accounts stop admins locking themselves out. Groups make access manageable. Least privilege limits the damage any one account can do.

**How it was proven:** the audit log, summarized in `docs/evidence/phase-1-audit-log.md`. Reading it caught a real gap: the break-glass group was missing its second account.

## Phase 2: Conditional Access (done)

**Goal:** replace Microsoft's one-size-fits-all security defaults with targeted policies, rolled out the way a real company would.

**What was built**

| Policy | What it does | State |
| --- | --- | --- |
| CA001-All-BlockLegacyAuth | Blocks old protocols that can't do MFA | On |
| CA002-Admins-RequireMFA | MFA for admin roles, including Global Reader | On |
| CA003-All-RequireMFA | MFA for everyone | On |
| CA004-Admins-RequireCompliantDevice | Admin roles must use a compliant, Intune-managed device | On |
| CA005-All-SignInRisk-MFA | Fresh MFA when a sign-in looks risky | Report-only |
| CA006-All-UserRisk-PasswordChange | MFA plus password change when an account looks compromised | Report-only |

Every policy excludes `SG-BreakGlass`.

**How:** built in report-only mode, tested with the What If tool and the sign-in logs' Report-only tab, then security defaults disabled and the policies turned On in the same sitting (0009, 0012, 0013). Group-based licensing assigned the P2 trial licenses (0008).

**Why it matters:** Conditional Access is the core of Zero Trust in Microsoft environments, and the most common thing identity engineers are asked to design.

**How it was proven** (`docs/evidence/phase-2-conditional-access.md`)
- Before and after: a test admin's sign-in showed "Security defaults" before, and CA002 "Success" after.
- What If: the emergency account gets 0 policies, and the pilot user gets CA003.
- The policies themselves, exported as JSON in `policies/conditional-access/`.

- CA004: the lab admin's sign-in from the VM, with Global Administrator active, showed Report-only: Success before the policy was switched On. After it was On, the same admin was blocked on the unmanaged host ("Device must comply...") and allowed on the VM.

**Done when:** all six policies are in their intended state and exported. Done on 2026-12-18, with CA004 turned On after the Intune work in Phase 4.

## Phase 3: Privileged Identity Management (done)

**Goal:** zero standing privilege. Admin rights exist only when someone needs them, for a limited time, with a reason, MFA and, for the most powerful role, a second person's approval.

**What was built**
- Global Administrator: the lab admin is eligible, not active. Activation needs MFA, a justification and approval from one of two approvers, and lasts at most 2 hours (0010).
- Helpdesk Administrator and User Administrator: eligible, with lighter rules (MFA, justification, 4 hours, no approval). This is called tiering (0011).
- Eligibility expires after 1 year, which forces a yearly decision.
- The two emergency accounts stay permanent. That's the safeguard against a PIM lockout.

**Why it matters:** IAM decides who has access. PAM/PIM decides how and when the most powerful access is used. This is what separates an identity engineer from an identity security engineer.

**How it was proven:** a request was approved by the second person, the role activated with an end time, and the access review agent reported "Standing Global Administrators: 2 (break-glass only), Findings: none."

**Optional extras:** review PIM alerts. Try an access review of Global Administrator, and record it even if licensing blocks it.

## Phase 4: Intune (done)

**Goal:** device trust. Admins can only work from a managed, encrypted, compliant computer.

**Done so far:** Intune Plan 1 trial, a Windows 11 Enterprise Hyper-V VM joined to Entra and auto-enrolled (0014), compliance and BitLocker policies with the device reporting Compliant (0015), and CA004 On so admin roles can only be used from it (0016).

**Also done:** BitLocker recovery key confirmed in Entra (0015), and the Windows security baseline applied with 0 errors and 0 conflicts (0017).

**Done when:** the VM shows Compliant, BitLocker's recovery key is stored in Entra, and CA004 blocks a non-compliant browser but allows the VM.

## Phase 5: AI agent (done)

**Goal:** show that AI agents are identities and govern one the right way.

**What was built** (0006, `agent/SPONSOR.md`)
- Its own identity: an app registration. Entra Agent ID needed an Agent 365 license, so it wasn't used.
- A certificate instead of a password, with a private key that can't be copied off the PC.
- Two read-only permissions, checked at runtime. It refuses to run with any more.
- A named sponsor and owner, a 90-day review and a kill switch.
- Every action logged.
- It reads active and eligible (PIM) role assignments and flags risks. Its findings caused real fixes: the extra Global Admin (0007), and standing roles moved into PIM (0011).

**Guardrail proven (2026-12-21):** with an extra permission (User.Read.All) granted, the agent refused to run and logged the refusal. After consent was revoked, it ran normally (0006).

**AI summary (2026-12-21):** added with a local model. Its first recommendations were all wrong, which is why it is labelled unverified and the agent can't change anything (0006).

**Done when:** the summary works and the guardrail is proven. Done on 2026-12-21.

## Phase 6: Export as code (done)

**Goal:** configuration that anyone can review, compare and rebuild, not just screenshots.

**What was built:** an inventory export, the Conditional Access export, and the PIM settings export, each with redaction. Privileged reads run from the compliant VM with Global Reader, not Global Administrator (0018).

**How it was proven:** the first PIM export showed Helpdesk Administrator and User Administrator didn't require a justification, though decision 0011 said they did. The setting was fixed and a second export confirmed it. That's drift detection: the export compares what's live with what was decided.

**Done when:** PIM and Conditional Access exports match the decision records. Done on 2026-12-21: CA002 and CA004 both include Global Reader in the export.

---

# Part 2: The scripts

Each script uses Microsoft Graph, Microsoft's API for Entra and Microsoft 365, through the Microsoft Graph PowerShell modules. They run in one of two ways:

- **Delegated:** the script acts as you, the signed-in admin, and can do only what you can, limited further to the permissions it asks for. Used by the export scripts.
- **App-only:** the script acts as its own identity, with no person signed in. Used by the agent.

All scripts are **read-only**. None of them change the tenant.

### `scripts/Check-Redaction.ps1`

- **What it is:** a safety scan run before anything is published.
- **What it does:** looks through every file Git tracks for tenant, object and app IDs, `.onmicrosoft.com` domains, email addresses, secrets, private keys, tokens and certificate thumbprints. It exits with an error if it finds any.
- **Why it matters:** a public portfolio must never leak tenant details. Doing the check in code is more reliable than remembering to.
- **When it runs:** automatically before every `git push`, through the pre-push hook. You can also run it by hand.
- **Lesson:** it first flagged ignored files that never leave the PC. Tuning it to tracked files only removed the false alarms (see the commit history).

### `.git\hooks\pre-push` (not in the repo, lives on your PC)

- **What it is:** a two-line hook Git runs before each push. Hooks aren't copied by `git clone`, so every copy of the repo (the host and the VM) needs its own.
- **What it does:** runs `Check-Redaction.ps1`. If that fails, the push is stopped.
- **Why it matters:** it turns a habit into a control.

### `scripts/Export-LabInventory.ps1`

- **What it is:** a snapshot of the lab's users, groups, role assignments and authentication methods policy.
- **Runs as:** you (delegated), with four read-only permissions.
- **Writes:** full detail to `raw\`, which Git ignores, and a names-only summary to `docs/evidence/graph-export-summary.md`.
- **Why it matters:** it proves you can inventory a tenant from code, which is the start of every audit or migration.

### `scripts/Export-ConditionalAccess.ps1`

- **What it is:** an export of each Conditional Access policy as JSON.
- **Runs as:** you (delegated). It needs `Policy.Read.All`, plus permission to read group, user and role names so IDs can be swapped for names.
- **Writes:** raw copies to `raw\conditional-access\` (ignored), and redacted copies to `policies/conditional-access/`. In the redacted copies, IDs become names like `group:SG-BreakGlass` or `role:Global Administrator`, and anything else becomes `<ID>`.
- **Why it matters:** policies become readable, comparable and reviewable. A hiring manager can open CA002 and see exactly which 15 roles it covers and that break-glass is excluded.
- **Why Global Admin was activated first:** the first run needed admin consent for `Policy.Read.All`. Later runs use Global Reader, from the compliant VM (0018).

### `scripts/Export-PimSettings.ps1`

- **What it is:** an export of the PIM settings for every Entra role that has an eligible or active assignment, plus who holds each role and until when.
- **Runs as:** you (delegated), with `RoleManagement.Read.Directory` and `User.ReadBasic.All`, both already consented. Needs an active Global Reader role, run from the VM.
- **Writes:** raw responses to `raw\pim\` (ignored), redacted JSON per role to `policies/pim/`, and a table to `docs/evidence/pim-role-settings.md`.
- **Why it matters:** decision records say what was intended. This proves what's live. Its first run found two roles missing a required justification (0011).

### `agent/Invoke-AccessReviewAgent.ps1`

- **What it is:** the AI agent. It reviews who holds admin roles and reports risks for a human to act on.
- **Runs as:** its own app identity (app-only), signing in with a certificate from your Windows certificate store, using the client ID, tenant ID and thumbprint in `agent.config.json` (which Git ignores).
- **Step by step:**
  1. Signs in with the certificate.
  2. Checks its own permissions and refuses to run if it holds anything beyond `RoleManagement.Read.Directory` and `User.ReadBasic.All`.
  3. Reads active role assignments (permanent, time-bound and PIM-activated) and eligible PIM assignments.
  4. Applies rules: at most 2 standing Global Admins, flag permanent lower-tier roles, flag non-human identities with admin roles, flag unreadable names.
  5. Optionally asks an AI model for a summary, sending names only and treating them as data, not instructions.
  6. Writes a report to `agent/reports/` and prints a summary to the console.
  7. Logs every step to `agent/logs/` (ignored).
- **Why it matters:** it's a governed non-human identity with least privilege, accountability, audit and a human in the loop. That's the model for AI agents in companies.

### The certificate commands (run once, not saved as a script)

- `New-SelfSignedCertificate` created the agent's key pair in your Windows certificate store, marked non-exportable, valid 6 months.
- `Export-Certificate` saved only the public half (`.cer`), which was uploaded to the app registration.
- **Why it matters:** a certificate can't be pasted into code the way a password can. Production would use a certificate from a trusted authority, stored in Azure Key Vault.

---

## Official documentation

- [Security defaults](https://learn.microsoft.com/entra/fundamentals/security-defaults)
- [Emergency access accounts](https://learn.microsoft.com/entra/identity/role-based-access-control/security-emergency-access)
- [Least privileged roles by task](https://learn.microsoft.com/entra/identity/role-based-access-control/delegate-by-task)
- [Block legacy authentication](https://learn.microsoft.com/entra/identity/conditional-access/policy-block-legacy-authentication)
- [Require MFA for administrators](https://learn.microsoft.com/entra/identity/conditional-access/policy-old-require-mfa-admin)
- [Require MFA for all users](https://learn.microsoft.com/entra/identity/conditional-access/policy-all-users-mfa-strength)
- [What is PIM](https://learn.microsoft.com/entra/id-governance/privileged-identity-management/pim-configure)
- [PIM role settings](https://learn.microsoft.com/entra/id-governance/privileged-identity-management/pim-how-to-change-default-settings)
- [App-only authentication with Graph PowerShell](https://learn.microsoft.com/powershell/microsoftgraph/app-only)
- [Certificate vs. secret credentials](https://learn.microsoft.com/entra/identity-platform/how-to-add-credentials)
- [Agent ID platform](https://learn.microsoft.com/entra/agent-id/what-is-agent-id-platform)
