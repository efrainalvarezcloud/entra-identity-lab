# 0008 Entra ID P2 trial and group-based licensing

Status: Trial active. Billing check open.

Problem: Conditional Access needs Entra ID P1, and PIM and risk-based policies need P2. The Free tier can't do Phases 2 and 3.
Choice: Activated the Entra ID P2 free trial from Entra > Billing > Licenses > Try / Buy. It shows 100 licenses. The Microsoft 365 E5 trial is saved for Intune in Phase 4, so the free trials run back to back for about two months.
  - A separate checkout page (signup.microsoft.com) offered P2 at $10.50 per user per month on a 1-year subscription that starts after one free month unless canceled. Not completed. Quantity there scales the bill, so 25 "free" licenses would have meant about $3,150 for the year if forgotten.
  - Licenses assigned to groups (SG-IT, SG-HR, SG-Sales, SG-Lab-Admins, SG-BreakGlass), not to individuals: 11 licenses. Group-based licensing is itself a P1 feature. Joining or leaving a group grants or removes the license automatically.
  - License assignment now happens in the Microsoft 365 admin center, not in Entra.
Open item: Confirm the trial's end date and that no paid P2 subscription exists. The lab admin can't see billing subscriptions by design. The billing owner (personal account) must check Your products.
What broke:
Rollback: Remove group license assignments in the Microsoft 365 admin center. Let the trial expire.
Result:
