# Entra ID Identity & Endpoint Lab

I built a separate Microsoft Entra ID tenant and secured it the way a production tenant would be: no standing admin access outside two emergency accounts, admin work only from a compliant device, and live settings exported to Git so they can be checked against what was intended.

**Skills shown:** Conditional Access · Privileged Identity Management (PIM) · Intune · Microsoft Graph PowerShell · workload identities

## What I found and fixed

| Result | Proof |
| --- | --- |
| **Caught configuration drift.** My records said two admin roles required a justification. The PIM export showed they didn't, and that both allowed permanent assignments. Fixed, then confirmed by re-export | [Drift](https://github.com/efrainalvarezcloud/entra-identity-lab/commit/0230b47) · [Fix 1](https://github.com/efrainalvarezcloud/entra-identity-lab/commit/872b5cd) · [Fix 2](https://github.com/efrainalvarezcloud/entra-identity-lab/commit/bddfb69) |
| **Blocked admin access from an unmanaged PC.** The same admin was allowed on the Intune-compliant VM | [Test results](docs/evidence/phase-2-conditional-access.md) · [Policy export](policies/conditional-access/CA004-Admins-RequireCompliantDevice.json) |
| **Removed an unneeded Global Administrator.** My access review script flagged a fourth one that Entra had assigned by default | [Before and after](https://github.com/efrainalvarezcloud/entra-identity-lab/commit/b52a703) · [Decision](decisions/0007-tenant-creator-role.md) |
| **Diagnosed a 403 after PIM activation.** The cached token was issued before the role was active | [Decision](decisions/0018-privileged-tooling-on-the-paw.md) |

## What's running

| Area | Current state |
| --- | --- |
| Conditional Access | 4 policies enforced: block legacy authentication, MFA for admin roles, MFA for all users, compliant device for 16 admin roles. 2 risk-based policies in report-only |
| PIM | Global Administrator needs MFA, a justification and approval, for up to 2 hours. Global Reader, Helpdesk and User Administrator need MFA and a justification, for up to 4 hours |
| Intune | One Windows 11 VM: compliance policy, BitLocker with the recovery key in Entra, Windows security baseline ([evidence](docs/evidence/intune-device-status.md)) |
| Access review agent | Read-only PowerShell with its own app identity and certificate. It refuses to run if it holds more than two approved Graph permissions |

## Architecture

```mermaid
flowchart LR
    Admin["Lab admin"] -->|"activates role"| PIM["PIM<br/>MFA, reason, approval"]
    PIM --> CA["Conditional Access"]
    VM["Windows 11 VM<br/>Intune compliant"] -->|"allowed"| CA
    PC["Unmanaged PC"] -->|"blocked"| CA
    CA --> Entra["Entra ID and Intune admin"]
    Agent["Access review agent<br/>own identity, read-only"] --> Graph["Microsoft Graph"]
    Graph --> Report["Report for a person to act on"]
```

## Limits

- One admin, eight made-up users and one device. This shows design and testing, not scale.
- Report-only periods were short because there are no real users. In production they would run until sign-in data showed no impact.
- The compliant VM runs on an everyday PC. A production privileged access workstation needs a trusted host.
- The agent's findings come from fixed rules. Its optional AI summary is labelled unverified: in the first run, all three of its recommendations were wrong.
- The exports are redacted for review. They can't be imported to rebuild the tenant.
- The lab runs on trial licenses that end in January 2027.

## Where to look next

| Folder | Contents |
| --- | --- |
| [`docs/lab-walkthrough.md`](docs/lab-walkthrough.md) | Every phase explained in plain language |
| [`decisions/`](decisions) | What I chose, what broke, and how to roll it back |
| [`docs/evidence/`](docs/evidence) | Test results, log reviews and settings summaries |
| [`policies/`](policies) | Redacted Conditional Access and PIM exports |
| [`scripts/`](scripts) | Export scripts and the redaction check |
| [`agent/`](agent) | Access review agent, its permissions and its reports |
| [`runbooks/`](runbooks) | Break-glass procedure |

No employer or client tenants, data, scripts or credentials are used. Tenant IDs, object IDs, domains and secrets are kept out of this repo.