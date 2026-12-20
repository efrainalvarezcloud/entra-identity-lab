# 0019 Enhanced session on the PAW VM

Status: Done on 2026-12-20.

Problem: The security baseline (0017) stopped Hyper-V enhanced session, which connects over Remote Desktop internally. Working in basic session meant no clipboard, no file copy and no resizing, which slowed every admin task on the PAW.
Choice: allow the lab admin to sign in through enhanced session only, managed through Intune.
  - ACCT-Win-RDPUsers-PAW (Endpoint security > Account protection > Local user group membership): adds the lab admin to the VM's local Remote Desktop Users group. Not Administrators: least privilege.
  - BASE-Win-Security, User Rights > "Allow remote desktop services log on": Remote Desktop Users (*S-1-5-32-555) added next to Administrators (*S-1-5-32-544). The right is granted to the group, so who gets access is changed through membership, not by editing the hardening setting.
  - Network RDP stays off. Considered and rejected: RDP from the host over the network. It opens port 3389 to the whole home network, and an Entra-joined device rejects RDP from a PC that isn't Entra joined unless its sign-in checks are weakened.
Risk accepted: enhanced session runs over Hyper-V's internal channel, so it adds no network exposure. The host already controls the VM completely through Hyper-V (console, disk, memory), so the host is already part of the PAW's trust chain; this doesn't add a new path. That is the lab's real limitation: a production PAW is dedicated hardware or a VM on a trusted host, never one hosted on an everyday PC.
Rollback: remove the lab admin from ACCT-Win-RDPUsers-PAW, or remove *S-1-5-32-555 from the baseline's user right. Basic session keeps working either way.
Result: after an Intune sync and restart, the lab admin signs in through enhanced session. Global Administrator was activated for the change and deactivated afterwards.
