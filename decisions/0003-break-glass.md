# 0003 Break-glass accounts

Problem: If MFA, Conditional Access or PIM goes wrong, I could lock myself out of the tenant.
Choice: Two cloud-only Global Admin accounts with non-obvious names and 32+ character passwords stored in a password manager. Planned synced passkeys for MFA.
What broke: Passkey registration didn't complete. Cause not yet found. Fell back to Microsoft Authenticator.
Risk accepted: Both accounts depend on one phone for now. In production I'd use hardware FIDO2 keys kept in separate safes.
Rollback: Delete or disable the accounts in Entra ID > Users.
Result: Both accounts sign in with MFA. Passkeys to retry later.
