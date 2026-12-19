# 0016 CA004: admin work only from a compliant device

Status: Decided: On. Waiting on prerequisites (see below).

Problem: MFA and PIM prove who is acting. They don't stop a stolen session, or an admin working from an unmanaged, unencrypted, possibly infected computer.
Choice: CA004-Admins-RequireCompliantDevice, turned On. All admin work is done from the Intune-managed, BitLocker-encrypted, compliant VM. That's a lightweight privileged access workstation (PAW).
  - Users: the same 14 admin roles as CA002 (Microsoft's recommended minimum list). Exclude SG-BreakGlass.
  - Target resources: all resources. Grant: require device to be marked as compliant.
  - Considered and rejected: leaving it in report-only for convenience. The point of the lab is to work the way a security-conscious organization would, not to take shortcuts because it's a lab.
How it fits with PIM: directory-role policies apply once a role is active. Activation itself happens before the role is active, so an admin can always activate from anywhere. Every admin session after activation must come from the compliant device. Break-glass stays excluded as the recovery path.
Prerequisites before switching from report-only to On:
  1. Done: the VM shows Compliant overall, after the Defender definitions were updated (see 0015).
  2. Report-only evidence: a sign-in from the unmanaged host browser would fail, and one from Edge on the VM would succeed.
  3. What If for an emergency access account: 0 policies apply.
  4. A decision on Billing Administrator, whether it's excluded from CA004 or billing work moves to the VM.
What broke:
Rollback: Set CA004 to Report-only or Off from the compliant VM, or with a break-glass account if no compliant device is available.
Result:
