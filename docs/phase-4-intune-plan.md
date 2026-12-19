# Phase 4 plan: Intune (device trust)

Goal: admins can only do admin work from a managed, encrypted, compliant computer. This adds the device signal to identity, and finishes CA004.

## Why this matters

Identity controls (MFA, PIM) prove *who* is signing in. Device controls prove *what* they're signing in from. An attacker with a stolen password and MFA approval still fails CA004 if their computer isn't enrolled and compliant. "Identity & Endpoint Engineer" means both halves.

## Requirements (Microsoft Learn)

| Item | Requirement |
| --- | --- |
| Intune license | Intune Plan 1 trial, free for 30 days. Sign in with the existing admin account so it's added to this tenant. Needs Global Administrator |
| Host PC | Windows 10 or 11 **Pro or Enterprise** to run Hyper-V. Home can't. CPU virtualization turned on |
| Test VM | Windows 11, Generation 2, Secure Boot and virtual TPM on, at least 4 GB RAM, 2 virtual processors, 64 GB disk |
| Windows in the VM | Needs its own license. A time-limited Windows 11 Enterprise evaluation image is the usual lab choice |
| Automatic enrollment | Entra ID P1 or higher (P2 trial already active) |

## Steps

| # | Step | What it proves |
| --- | --- | --- |
| 0 | Check the host PC can run Hyper-V | Prerequisites before spending trial days |
| 1 | Activate Global Administrator (PIM), start the Intune trial on the existing tenant, check billing | Trials land in the right tenant, with no surprise charges |
| 2 | Assign Intune licenses to a group (SG-Intune-Pilot: lab admin, systems administrator) | Group-based licensing again |
| 3 | Set MDM user scope to Some > SG-Intune-Pilot | Only intended users auto-enroll |
| 4 | Build the VM, join it to Entra during Windows setup ("Set up for work or school") | Entra join plus automatic Intune enrollment |
| 5 | Compliance policy: BitLocker, Secure Boot, firewall, minimum OS version. Mark devices with no policy as Not compliant | The device reports Compliant or Not compliant |
| 6 | Disk encryption policy: BitLocker with the recovery key stored in Entra | Encryption is enforced, and recovery is possible |
| 7 | Windows security baseline assigned to the pilot devices | Hardened configuration from Microsoft's recommendations |
| 8 | CA004-Admins-RequireCompliantDevice: report-only, test, then On | Admin sign-ins from the host browser fail, and from the VM succeed |

## CA004 design questions (decide at step 8)

- Directory-role policies apply when a role is active. With PIM, an admin is in scope after activating, so admin work then requires the compliant VM. That's a lightweight version of a privileged access workstation.
- Break-glass stays excluded, as always.
- Start in report-only, because this is the policy most likely to lock out the lab admin's daily browser.

## Evidence to capture

- Device in Intune: Compliant, Entra joined, primary user
- BitLocker recovery key present in Entra (don't publish the key)
- Compliance policy settings (export later in Phase 6)
- CA004 What If and sign-in logs: blocked from host, allowed from VM

## Fallback if the host PC can't run Hyper-V

- Azure VM: Windows 11 Enterprise with Trusted Launch, paid from the Azure free account credit if it's still valid. Stop the VM when not in use.
- Other hypervisors can work if they provide Secure Boot and a virtual TPM.
