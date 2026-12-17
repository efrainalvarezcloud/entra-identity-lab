# 0005 Security groups and least-privilege roles

Problem: Access given to individual people doesn't scale and is hard to review.
Choice: Security groups with assigned membership, named with an SG- prefix: SG-IT, SG-HR, SG-Sales, SG-Lab-Admins, SG-BreakGlass, SG-CA-Pilot.
  - Assigned membership, because dynamic groups need Entra ID P1.
  - Not role-assignable, because that needs P1 and can't be changed after creation.
  - SG-BreakGlass is excluded from every Conditional Access policy.
  - SG-CA-Pilot gets each new policy first, before everyone.
Roles: Helpdesk Administrator for the helpdesk technician (password resets for non-admins). User Administrator for the systems administrator (create and delete users). Neither needs Global Admin.
What broke: The groups were created before the second break-glass account existed, so SG-BreakGlass held only one of the two accounts. Found by reviewing member counts in the audit log.
Fix: Added the second break-glass account to SG-BreakGlass.
Rollback: Remove role assignments in Roles & admins. Delete groups in Groups > All groups.
Result: 6 groups and 2 least-privilege role assignments, confirmed in the audit log.
Lesson: When a group is used as a policy exclusion, check its membership after every account change. A missing member means a missing safety net.
