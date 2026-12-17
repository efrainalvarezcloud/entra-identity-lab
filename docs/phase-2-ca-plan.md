# Phase 2 plan: Conditional Access

Goal: replace security defaults with Conditional Access policies that give the same protection, plus finer control, rolled out the way a real company would: report-only first, pilot group second, everyone last.

## Licensing

Conditional Access needs Entra ID P1. Risk-based policies need P2. Plan: activate the Entra ID P2 free trial (30 days) for Phases 2 and 3, and save the Microsoft 365 E5 trial for Intune in Phase 4. That stretches the free time to about two months.

## Order of operations

1. Activate the trial. Check Billing for auto-renew right away.
2. Assign P2 licenses to users. Use group-based licensing, which is itself a P1 feature.
3. Disable security defaults. MFA for admin portals stays enforced by Microsoft's mandatory MFA, but everything else security defaults did is now off. Move fast through steps 4 and 5.
4. Turn CA001 and CA002 On right away. Admins already have MFA registered, so the risk is low, and this closes the gap.
5. Create CA003 in report-only, targeted at SG-CA-Pilot. Watch the sign-in logs for 1 to 2 days, test with What If, then widen it to All users.
6. CA004 waits for Phase 4 (a compliant device needs Intune).
7. CA005 and CA006 (risk-based) start report-only. They need P2.

Rule for every policy: exclude SG-BreakGlass. No exceptions.

## Policies

| Name | Users | Target resources | Condition | Grant | First state |
| --- | --- | --- | --- | --- | --- |
| CA001-All-BlockLegacyAuth | All users, exclude SG-BreakGlass | All resources | Client apps: Exchange ActiveSync, Other clients | Block | On (after a short report-only check) |
| CA002-Admins-RequireMFA | Directory roles: Global Admin, Privileged Role Admin, Security Admin, Conditional Access Admin, User Admin, Helpdesk Admin. Exclude SG-BreakGlass | All resources | None | Require authentication strength: MFA | On |
| CA003-All-RequireMFA | SG-CA-Pilot first, then All users. Exclude SG-BreakGlass | All resources | None | Require authentication strength: MFA | Report-only |
| CA004-Admins-RequireCompliantDevice | Same roles as CA002. Exclude SG-BreakGlass | All resources | None | Require device marked compliant | Report-only (Phase 4) |
| CA005-All-SignInRisk-MFA | All users, exclude SG-BreakGlass | All resources | Sign-in risk: medium and high | Require MFA, sign-in frequency every time | Report-only (needs P2) |
| CA006-All-UserRisk-PasswordChange | All users, exclude SG-BreakGlass | All resources | User risk: high | Require MFA and password change | Report-only (needs P2) |

## Naming convention

`CA###-Who-What`. The number keeps policies in order. "Who" and "What" tell anyone reading the list what each policy does without opening it.

## How each policy gets tested

- **What If tool** (Conditional Access > Policies > What If): pick a user and an app, and see which policies apply. Run it for a pilot user, a normal user, an admin and a break-glass account.
- **Sign-in logs**: open a sign-in, then the **Report-only** tab. It shows what the policy *would* have done.
- **Real sign-in**: sign in as Dana or Kayla (pilot) in a private window.

## Evidence to capture for the repo

- Screenshot of each policy's settings (redacted)
- What If results for a break-glass account, showing no policies apply
- One report-only sign-in result
- Decision record per policy: 0006 onward
