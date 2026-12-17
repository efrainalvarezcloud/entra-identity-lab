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

Security defaults: disabled. Microsoft-managed policies: 0.

## Least privilege seen along the way

Opening sign-in logs while signed in as the Helpdesk Administrator test user returned 401 "Insufficient privileges." Helpdesk Administrator can reset passwords but can't read logs. The least-privileged role for reading sign-in logs is Reports Reader.

## Pending

What If for an emergency access account: expected result is no policies apply.
