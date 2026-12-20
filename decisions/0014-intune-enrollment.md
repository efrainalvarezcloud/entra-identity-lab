# 0014 Intune trial and device enrollment

Status: Done. Device enrolled, renamed and compliant.

Problem: Identity controls prove who is signing in, not what device they're using. CA004 (compliant device for admins) needs devices managed by Intune.
Choice:
  - Intune Plan 1 free trial added to the existing tenant by signing in with the lab admin account. A new account would have created a separate tenant that can't be merged later.
  - SG-Intune-Pilot (lab admin, systems administrator) licensed through group-based licensing.
  - Automatic enrollment scoped to "Some: SG-Intune-Pilot", so only pilot users' devices enroll.
  - Test device: Hyper-V VM on the host PC (Windows Pro). Generation 2, Secure Boot, virtual TPM, 6 GB RAM, 2 vCPU, 80 GB disk. Windows 11 Enterprise evaluation.
  - Install media downloaded with Start-BitsTransfer. Microsoft's published hash list covered 25H2 but the evaluation offered 26H2, so integrity was checked with the Authenticode signature on setup.exe instead.
What broke:
  - The first VM was joined to Entra during Windows setup before Intune existed, so it joined but didn't enroll. Enrollment only fires automatically at join time.
  - The usual fix (the local "automatic MDM enrollment" group policy) needs local admin rights. The joining user wasn't a local admin on the device (the Global Administrator role was eligible only, not active, at join time), and setup created no local account. There was no way in.
  - Fixed by deleting the VM and its stale Entra device object, then rebuilding in the right order: Intune and enrollment scope first, then join during Windows setup.
Lesson: Order matters. Set up MDM before devices join, which is the same principle as Windows Autopilot. Also remove stale device objects when a device is rebuilt.
Rollback: Delete the device in Intune and Entra. Remove the user from SG-Intune-Pilot.
Result: The rebuilt VM is Entra joined and listed in Intune. Renamed from the random setup name to LAB-WIN11-01 with the Intune Rename action, so devices follow a naming standard. Intune shows it as Compliant and Corporate-owned.
