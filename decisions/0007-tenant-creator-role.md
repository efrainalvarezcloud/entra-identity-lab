# 0007 Tenant creator's Global Administrator role

Status: Done. Global Administrator removed. No Entra Billing Administrator assignment exists (checked 2026-12-21).

Problem: The access review agent's first run flagged 4 Global Administrators against a lab limit of 3. The fourth is the personal Microsoft account that created the tenant through the Azure free account sign-up. Entra makes the creator a Global Administrator automatically. That account also owns the billing account.
Options considered:
  - Keep it as a documented exception and raise the limit to 4.
  - Downgrade it to Billing Administrator. Chosen.
Choice: Remove Global Administrator from the tenant creator account and assign Billing Administrator, the role it actually needs for trials and payments.
  - Identity administration stays with the lab admin account, with the two break-glass accounts as the recovery path.
  - Separation of duties: the account that controls spending doesn't administer identity, and the identity admin has no billing role.
  - The change is made by the lab admin, not by the account losing the role.
  - Order: assign Billing Administrator first, then remove Global Administrator, so the account is never left without the access it needs.
Note: Entra roles and Azure roles are separate. The creator account stays Owner of the Azure subscription (Azure RBAC). This change only affects its Entra directory role.
What broke: The agent's next run showed Global Administrator removed, but no Billing Administrator assignment for the creator account. Either it didn't save, or billing access was granted as a billing-account role in the Microsoft 365 admin center, which isn't an Entra directory role.
Rollback: Roles & admins > Global Administrator > Add assignments > the creator account.
Result: The agent's re-run showed 3 Global Administrators (lab admin and both break-glass accounts) and no findings. The loop worked end to end: agent finding, human decision, change, verified by the next run.
Follow-up (2026-12-21): Roles & admins > Billing Administrator has no assignments, so the planned Entra role was never in place. Payments are handled through the billing account, which has its own roles separate from Entra directory roles. Not assigning the Entra role is the least-privilege outcome: nothing needed it.
Lesson: The finding came from the agent, not from a manual check. A small read-only reviewer caught a default that most tenants never revisit.
