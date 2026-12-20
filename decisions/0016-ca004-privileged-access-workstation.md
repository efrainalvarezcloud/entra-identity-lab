# 0016 CA004: admin work only from a compliant device

Status: Done. On since 2026-12-18; enforcement proven on 2026-12-19.

Problem: MFA and PIM prove who is acting. They don't stop a stolen session, or an admin working from an unmanaged, unencrypted, possibly infected computer.
Choice: CA004-Admins-RequireCompliantDevice, turned On. All admin work is done from the Intune-managed, BitLocker-encrypted, compliant VM. That's a lightweight privileged access workstation (PAW).
  - Users: 15 admin roles. Microsoft's recommended list, minus Billing Administrator, plus Intune Administrator and (from 2026-12-19, see 0018) Global Reader. Exclude SG-BreakGlass only.
  - Target resources: all resources. Client apps: all. Device platforms: not configured, so every platform must be compliant. Grant: require device to be marked as compliant.
  - Considered and rejected: leaving it in report-only for convenience. The point of the lab is to work the way a security-conscious organization would, not to take shortcuts because it's a lab.
How it fits with PIM: directory-role policies apply only to active role assignments. An eligible admin isn't in scope until they activate, and must sign in again after activating. Every admin session after that must come from the compliant device. Break-glass stays excluded as the recovery path.
Prerequisites before switching from report-only to On:
  1. Done: the VM shows Compliant overall, after the Defender definitions were updated (see 0015).
  2. Done: with Global Administrator activated through PIM, the lab admin's sign-in from Edge on the VM showed "CA004: Report-only: Success". The VM is the only compliant device in the tenant.
  3. Done: the exported policy shows SG-BreakGlass as the only exclusion. The earlier What If (0 policies for an emergency account) was run before CA004 existed and was not repeated.
  4. Done: Billing Administrator left out of CA004 (see below).
What broke: a review of the exported policy (`policies/conditional-access/`) found three scoping gaps in the first version, all fixed while it was still in report-only:
  - The lab admin account was excluded. CA004 would never have applied to the main admin account, which is the account a PAW policy exists to protect. Lockout protection comes from the break-glass accounts, not from excluding admins.
  - Android, iOS, macOS and Linux were excluded. Microsoft suggests this for report-only policies to avoid repeated certificate prompts, but left in place after switching On, an admin on a phone or Mac would skip the device check.
  - Billing Administrator was included. The only holder is the personal Microsoft account that created the tenant, which can't sign in to the VM as a tenant user, so it would be blocked. Billing Administrator can't change identities or policies; CA002 still requires MFA for it. Accepted exception. Intune Administrator was added instead, since Intune work now happens from the VM.
Rollback: set CA004 to Report-only or Off from the compliant VM, or with a break-glass account if no compliant device is available.
Result: CA004 On, exported and committed. Both sides proven:
  - Allowed: Edge on the compliant VM passes the device check, and the Intune admin center works from there as the lab admin.
  - Blocked: the lab admin, with Global Administrator active, signing in from an InPrivate window on the unmanaged host got "Device must comply with your organization's compliance requirements". Admin work is now only possible from the managed VM.
Follow-up: make the lab admin eligible for Intune Administrator without approval, so day-to-day Intune work doesn't need Global Administrator (update 0011).
