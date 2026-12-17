# 0002 Cloud-only lab admin account

Problem: The tenant was created with a personal Microsoft account. I want a native work account for daily admin work, separate from the account that owns billing.
Choice: Cloud-only account on the .onmicrosoft.com domain, Global Administrator for now, MFA with Microsoft Authenticator. In Phase 3 it moves to a PIM-eligible role instead of standing admin access.
What broke: Nothing yet.
Rollback: Remove the role assignment or delete the account in Entra ID > Users.
Result: Account created. MFA registered.
