# Entra ID Identity Lab

A personal Microsoft Entra ID lab built to practice identity governance end to end: users and groups, MFA, Conditional Access, Privileged Identity Management (PIM), Intune device compliance, and a small AI agent governed as its own identity.

Everything here runs in a separate test tenant with made-up users. No employer or client tenants, data, scripts or credentials are used.

## Architecture

```mermaid
flowchart LR
    subgraph Tenant["Lab tenant (Entra ID)"]
        Users["Test users<br/>IT / HR / Sales"] --> Groups["Security groups"]
        Admin["Lab admin<br/>(PIM eligible)"] --> PIM["PIM<br/>just-in-time roles"]
        BG["2 emergency access accounts<br/>(permanent, excluded from CA)"]
        Groups --> CA["Conditional Access"]
        PIM --> Roles["Entra roles"]
        Agent["AI agent identity<br/>(read-only, named sponsor)"] --> Graph["Microsoft Graph<br/>read-only permissions"]
    end
    Device["Windows VM<br/>(Intune compliant)"] --> CA
    CA --> Logs["Sign-in and audit logs"]
    Agent --> AgentLog["Agent action log"]
```

**Start here:** [docs/lab-walkthrough.md](docs/lab-walkthrough.md) explains every phase and script in plain language.

## Progress

| Phase | Topic | Status |
| --- | --- | --- |
| 1 | Entra basics: users, groups, break-glass, MFA | Done |
| 2 | Conditional Access (report-only first) | Done: CA001 to CA004 On (CA004 requires a compliant device for admin roles), risk-based CA005 and CA006 report-only |
| 3 | Privileged Identity Management | Done: all admin roles eligible through PIM; only break-glass is permanent |
| 4 | Intune device compliance | Done: VM enrolled and compliant, BitLocker with the recovery key in Entra, security baseline applied with no conflicts, CA004 On |
| 5 | AI agent with its own governed identity | Done: own identity, tested least-privilege guardrail, PIM-aware reviews, optional local AI summary (checked by a person) |
| 6 | Export configuration with Microsoft Graph PowerShell | Done: inventory, Conditional Access and PIM settings exported. The exports caught real drift, now fixed |

## Repo layout

| Folder | What's in it |
| --- | --- |
| `decisions/` | One short record per decision: problem, choice, what broke, rollback, result |
| `docs/` | Lab inventory, plus `docs/evidence/` with log reviews that prove each step |
| `policies/` | Redacted Conditional Access and PIM exports (JSON) |
| `runbooks/` | Step-by-step procedures (break-glass use, PIM activation, agent kill switch) |
| `scripts/` | Graph PowerShell export scripts and the pre-push redaction check |
| `agent/` | Agent code, permission list, sponsor note, sample log |

## Rules for this repo

- Only real, tested work is documented here. Anything blocked by licensing is recorded as blocked.
- No tenant IDs, object IDs, domains, secrets, keys, tokens or real email addresses. Run `scripts/Check-Redaction.ps1` before every push.
