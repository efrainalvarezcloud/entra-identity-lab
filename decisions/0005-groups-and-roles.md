# 0005 Security groups and least-privilege roles

Status: Planned. Fill in "What broke" and "Result" after building.

Problem: Access given to individual people doesn't scale and is hard to review.
Choice: Security groups with assigned membership, named with an SG- prefix: SG-IT, SG-HR, SG-Sales, SG-Lab-Admins, SG-BreakGlass, SG-CA-Pilot.
  - Assigned membership, because dynamic groups need Entra ID P1.
  - Not role-assignable, because that needs P1 and can't be changed after creation.
  - SG-BreakGlass is excluded from every Conditional Access policy.
  - SG-CA-Pilot gets each new policy first, before everyone.
Roles: Helpdesk Administrator for the helpdesk technician (password resets for non-admins). User Administrator for the systems administrator (create and delete users). Neither needs Global Admin.
What broke:
Rollback: Remove role assignments in Roles & admins. Delete groups in Groups > All groups.
Result:
