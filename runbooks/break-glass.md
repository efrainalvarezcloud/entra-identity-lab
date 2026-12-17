# Runbook: Use a break-glass account

Use only when normal admin access fails (MFA outage, Conditional Access lockout, PIM misconfiguration).

1. Get the account's credentials from the password manager.
2. Sign in to the Microsoft Entra admin center in a private browser window.
3. Fix only the problem that caused the lockout. Write down each change.
4. Sign out.
5. Rotate the account's password and update the password manager.
6. Review the sign-in and audit logs for the session.
7. Write a decision record describing what happened and why the account was used.

Test this runbook at least every 90 days, following Microsoft's emergency access guidance.
