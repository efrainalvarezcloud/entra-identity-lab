# Phase 4 evidence: Intune device status

Source: Microsoft Intune admin center, LAB-WIN11-01, captured 2026-12-21. Transcribed from screenshots, which are kept out of the repo because they show the tenant domain and IDs.

Device: Compliant, Corporate, managed by Intune.

## Compliance policies

| Policy | State |
|---|---|
| COMP-Win-Baseline | Compliant |
| Default Device Compliance Policy | Compliant |

## COMP-Win-Baseline settings

| Setting | State |
|---|---|
| Firewall | Compliant |
| Anti-Spyware | Compliant |
| Antivirus | Compliant |
| BitLocker | Compliant |
| Code Integrity | Compliant |
| Microsoft Defender Antimalware | Compliant |
| Real-time protection | Compliant |
| Secure Boot | Compliant |
| Microsoft Defender Antimalware security intelligence up-to-date | Compliant |
| Trusted Platform Module (TPM) | Compliant |

## Configuration policies

| Policy | Type | State |
|---|---|---|
| ACCT-Win-RDPUsers-PAW | Settings Catalog | Succeeded |
| BASE-Win-Security | Settings Catalog | Succeeded |
| ENC-Win-BitLocker | BitLocker | Succeeded |

## BitLocker recovery

A recovery key for the operating system drive is listed on the device. The key was not displayed or recorded.