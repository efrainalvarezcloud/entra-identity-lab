# 0013 Risk-based Conditional Access (Entra ID P2)

Status: Report-only.

Problem: CA001 to CA003 apply the same rules to every sign-in. A sign-in from an anonymous IP address, or a user whose password shows up in a leak, needs a stronger response automatically.
Choice: Two policies that use Microsoft Entra ID Protection risk signals (P2 feature):
  - CA005-All-SignInRisk-MFA: all users, exclude SG-BreakGlass, all resources. Sign-in risk Medium or High: require authentication strength Multifactor authentication, with sign-in frequency Every time. "Every time" forces fresh MFA for that risky sign-in, so an earlier MFA result in a stolen session can't satisfy it.
  - CA006-All-UserRisk-PasswordChange: all users, exclude SG-BreakGlass, all resources. User risk High: require MFA and a password change, so a likely-compromised account has to prove itself and replace the password.
Why report-only: a lab can't safely generate real risk detections, so these policies record what they would do without enforcing. In production they would go On after a review period in report-only.
What broke: Sign-in frequency "Periodic reauthentication" doesn't accept 0. The value must be 1 to 365. "Every time" is a separate option, and the right one for a risk policy.
Rollback: Set CA005 and CA006 to Off.
Result: 2026-12-18: both created in report-only.
Phase 2 state: CA001, CA002 and CA003 On. CA005 and CA006 report-only. CA004 (compliant device for admins) waits for Intune in Phase 4. Microsoft-managed policies: 0.
