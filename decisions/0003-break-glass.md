# 0003 Break-glass accounts

Problem: If MFA, Conditional Access or PIM goes wrong, I could lock myself out of the tenant.
Choice: Two cloud-only Global Admin accounts with non-obvious names and 32+ character passwords stored in a password manager. Planned synced passkeys for MFA.
What broke: Passkey registration didn't complete. Cause not yet found. Fell back to Microsoft Authenticator.
Status: Account 1 created and working. Account 2 not created yet. Microsoft recommends at least two, so this is open.
Risk accepted: The account depends on one phone for now. In production I'd use hardware FIDO2 keys kept in separate safes.
Rollback: Delete or disable the accounts in Entra ID > Users.
Result: One emergency account signs in with MFA. Second account and passkeys still to do.
