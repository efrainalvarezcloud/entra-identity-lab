# 0017 Windows security baseline

Status: Done. Applied to the VM with no errors or conflicts.

Problem: A compliance policy only checks a handful of settings. Everything else on the device (Defender, firewall, SmartScreen, credential protection, legacy protocols) stays at Windows defaults unless something hardens it.
Choice: BASE-Win-Security, from Intune's "Security Baseline for Windows 10 and later", version 26H2 (matches the VM's Windows build). Assigned to SG-Intune-Pilot. Created 2026-12-18.
  - Microsoft's recommended settings rather than a hand-built list: hundreds of settings, maintained and versioned by Microsoft, and a known reference point an auditor recognizes.
  - BitLocker is owned by ENC-Win-BitLocker (0015). If two policies set the same setting differently, Intune reports a conflict and neither value applies, so each setting should have one owner.
What broke:
  - Hyper-V enhanced session stopped accepting the lab admin: "To sign in remotely, you need the right to sign in through Remote Desktop Services." Enhanced session connects over Remote Desktop internally. Likely cause: the baseline limits "Allow log on through Remote Desktop Services" to local Administrators, and the lab admin isn't one (not yet confirmed against the baseline's User Rights value).
  - First decision: keep the restriction and work in basic session. Revisited the next day (0019): enhanced session restored for the lab admin through Remote Desktop Users, with network RDP still off. Adding Remote Desktop Users to the baseline's "Allow log on through Remote Desktop Services" right fixed it, which fits the cause above.
Rollback: Unassign the baseline in Intune, or apply the Hyper-V checkpoint "Before security baseline". That checkpoint was taken after the baseline was already assigned, so it's a known-good state rather than a pre-baseline one.
Result: Device status on 2026-12-20: LAB-WIN11-01 Succeeded (1 succeeded, 0 errors, 0 conflicts, 0 not applicable). No conflict with ENC-Win-BitLocker. The device stayed Compliant with the baseline applied.
