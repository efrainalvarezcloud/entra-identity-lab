# 0009 Conditional Access baseline replaces security defaults

Status: Done. Policies On, security defaults off, verified with a live sign-in and What If.

Problem: Security defaults give one fixed baseline with no exceptions, pilots or reporting. The lab needs targeted policies, a safe exclusion for emergency accounts, and evidence of what each policy does.
Choice: Two policies first, built in report-only mode, then turned On in the same sitting that security defaults were disabled.
  - CA001-All-BlockLegacyAuth: all users, all resources, client apps Exchange ActiveSync and Other clients, Block. Legacy protocols can't do MFA, so attackers use them to get around it.
  - CA002-Admins-RequireMFA: Microsoft's recommended minimum list of 14 admin roles (including Billing Administrator), all resources, require authentication strength Multifactor authentication.
  - Both exclude SG-BreakGlass.
  - Naming: CA###-Who-What.
Sequence: Create both in report-only > check with What If and the sign-in log's Report-only tab > disable security defaults > turn both On immediately.
Tradeoff: Microsoft's guidance is report-only first, then On after reviewing impact. Here the report-only period was short, because disabling security defaults removes protection right away and every admin already had MFA registered. A longer report-only period makes sense in a real organization with users who haven't registered yet.
What broke:
  - The role picker uses full role names. Shortened names didn't match, and look-alike roles (Global Reader, Global Secure Access Administrator, Authentication Policy Administrator) had to be skipped on purpose.
  - Checking sign-in logs as the Helpdesk Administrator test user returned 401 "Insufficient privileges." Helpdesk Administrator can't read sign-in logs (Reports Reader is the least-privileged role for that), which confirms the role is scoped to password resets.
  - Before the switch-over, the test user's sign-in showed "Security defaults" on the Conditional Access tab, and the new policies only appeared under Report-only.
  - CA001 and CA006 also excluded the lab admin, although the records said only SG-BreakGlass. Found by reviewing the exports on 2026-12-21, removed, and confirmed by re-export.
Rollback: Set CA001 and CA002 to Off or Report-only. To return to security defaults, delete all Conditional Access policies first (security defaults can't be enabled while any policy exists in any state), then enable it in Entra ID > Overview > Properties.
Result:
  - Confirmed: CA001 and CA002 On. Security defaults disabled. Microsoft-managed policies: 0.
  - Confirmed on 2026-12-18: What If for an emergency access account (Windows, browser, one cloud app) returned 0 policies that will apply. The break-glass exclusion works.
  - Confirmed: The helpdesk test user's sign-in to the Azure portal, a few minutes after the switch-over, showed CA002-Admins-RequireMFA: Success and CA001-All-BlockLegacyAuth: Not applied, with no security defaults row. Before the switch-over, the same user's sign-in showed only "Security defaults."
