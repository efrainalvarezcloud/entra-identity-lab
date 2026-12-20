# 0015 Compliance policy and BitLocker

Status: Done. Device Compliant in Intune; BitLocker recovery key stored in Entra.

Problem: "Managed" isn't the same as "healthy." CA004 needs a definition of a healthy device, and the device needs to actually meet it.
Choice:
  - COMP-Win-Baseline (Windows 10 and later), assigned to SG-Intune-Pilot. Based on Microsoft's recommended Windows compliance settings:
      - Device health: require BitLocker, Secure Boot and code integrity (checked through boot-time health attestation)
      - Device security: require firewall, TPM, antivirus and antispyware
      - Defender: require Microsoft Defender Antimalware and real-time protection
      - Password rules left out on purpose for now, to avoid locking the test VM mid-lab. They should be added in production.
  - Tenant-wide: "Mark devices with no compliance policy assigned as" changed from Compliant (the default) to Not compliant. With compliance-based Conditional Access, a device that never received a policy must not count as healthy.
  - ENC-Win-BitLocker (Endpoint security > Disk encryption), assigned to SG-Intune-Pilot: device encryption required, silent (no user prompts), recovery key saved to Microsoft Entra before encryption starts, recovery password rotation on.
Why both: the compliance policy checks the rule, and the encryption policy makes the device meet it. Without the encryption policy, the device would stay non-compliant forever.
Expected behavior: the device reports Not compliant until BitLocker finishes and a restart lets health attestation report Secure Boot and BitLocker. That can take up to an hour.
What broke: The policy also included "Microsoft Defender Antimalware security intelligence up-to-date." A freshly installed VM had out-of-date definitions, so 10 of 11 settings passed and the device stayed Not compliant. Updating Defender definitions inside the VM, then syncing, fixed it. A new device isn't compliant just because it's new. Its protections have to be current.
Rollback: Unassign or delete both policies. Turning off BitLocker on the device needs the recovery key or local admin rights.
Result: All 11 compliance settings pass, and the device reports Compliant in Intune. A BitLocker recovery key for LAB-WIN11-01 is listed on the device in Intune (Tools > BitLocker recovery keys), so the disk can be recovered without the device itself. The key is not recorded here.
