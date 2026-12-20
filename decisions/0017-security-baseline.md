# 0017 Windows security baseline

Status: Assigned. Deployment status and BitLocker overlap to confirm.

Problem: A compliance policy only checks a handful of settings. Everything else on the device (Defender, firewall, SmartScreen, credential protection, legacy protocols) stays at Windows defaults unless something hardens it.
Choice: BASE-Win-Security, from Intune's "Security Baseline for Windows 10 and later", version 26H2 (matches the VM's Windows build). Assigned to SG-Intune-Pilot. Created 2026-12-18.
  - Microsoft's recommended settings rather than a hand-built list: hundreds of settings, maintained and versioned by Microsoft, and a known reference point an auditor recognizes.
  - BitLocker is owned by ENC-Win-BitLocker (0015). If two policies set the same setting differently, Intune reports a conflict and neither value applies, so each setting should have one owner.
What broke:
Rollback: Unassign the baseline in Intune, or apply the Hyper-V checkpoint "Before security baseline". That checkpoint was taken after the baseline was already assigned, so it's a known-good state rather than a pre-baseline one.
Result:
