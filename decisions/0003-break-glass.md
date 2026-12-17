# 0003 Break-glass accounts

Problem: If MFA, Conditional Access or PIM goes wrong, I could lock myself out of the tenant.
Choice: Two cloud-only Global Admin accounts with non-obvious names and 32+ character passwords stored in a password manager. Planned synced passkeys (Bitwarden) for MFA.
What broke: Every passkey registration failed, on all three admin accounts, with "Passkey not registered." The audit log showed the passkey creation options succeeding, then "User failed to register Passkey" about 10 seconds later.
Root cause (found in the audit log): Opting in to passkey profiles created a Default passkey profile with passkeyTypes = 1 and attestation off. That value most likely means device-bound only, which blocks synced passkeys from password managers. The sign-in page's suggested causes (timeout, canceled request, private window) were a distraction.
Fix: Allowed Synced passkey type on the Default passkey profile, attestation still off.
Status: Both accounts created, meeting Microsoft's recommendation of at least two. Passkey registration after the fix: to confirm.
Risk accepted: MFA is Authenticator with a code. If those codes are stored in the same password manager as the passwords, one vault holds both factors. In production I'd use hardware FIDO2 keys kept in separate safes.
Rollback: Delete or disable the accounts in Entra ID > Users. Revert the passkey profile in Authentication methods > Passkey (FIDO2).
Result: Two emergency accounts with MFA. Test sign-in on both every 90 days.
Lesson: When a sign-in page gives a generic error, the audit log (Service = Authentication Methods) and the policy change history explain it.
