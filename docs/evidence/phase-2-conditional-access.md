# Phase 2 evidence: Conditional Access baseline

Source: Microsoft Entra admin center. Times in UTC. No IDs or domains recorded.

## Before and after

| When | Test user | Conditional Access tab showed | Meaning |
| --- | --- | --- | --- |
| Before switch-over | Helpdesk test user | Security defaults (Not applied, non-interactive). CA001 and CA002 only under Report-only | Security defaults still protecting the tenant. New policies observing only |
| 22:52, after switch-over | Helpdesk test user, Azure portal | CA002-Admins-RequireMFA: Success. CA001-All-BlockLegacyAuth: Not applied | CA002 enforced MFA. CA001 correctly ignored a modern browser sign-in |

## Policy state

| Policy | State | Excludes |
| --- | --- | --- |
| CA001-All-BlockLegacyAuth | On | SG-BreakGlass |
| CA002-Admins-RequireMFA | On | SG-BreakGlass |
| CA003-All-RequireMFA | On (since 2026-12-18) | SG-BreakGlass |
| CA005-All-SignInRisk-MFA | Report-only | SG-BreakGlass |
| CA006-All-UserRisk-PasswordChange | Report-only | SG-BreakGlass |

Security defaults: disabled. Microsoft-managed policies: 0.

## Least privilege seen along the way

Opening sign-in logs while signed in as the Helpdesk Administrator test user returned 401 "Insufficient privileges." Helpdesk Administrator can reset passwords but can't read logs. The least-privileged role for reading sign-in logs is Reports Reader.

## What If results (2026-12-18)

Same conditions each time: one cloud app, Windows, browser. The What If tool evaluates one app at a time. All the policies target All resources, so any app is a fair test.

| User | Policies that will apply | Meaning |
| --- | --- | --- |
| Emergency access account | 0 | Break-glass exclusion works. These accounts can't be locked out by Conditional Access |
| Pilot user (HR) | CA003-All-RequireMFA (report-only) | The pilot policy targets the right group. CA001 correctly doesn't apply to a modern browser |

## CA003 pilot

CA003-All-RequireMFA was created in report-only mode for SG-CA-Pilot only. The pilot user's interactive sign-ins within minutes of creating the policy showed "Not applicable" on the Report-only tab. New policies can take a few minutes to take effect, so a later sign-in is the real test.
