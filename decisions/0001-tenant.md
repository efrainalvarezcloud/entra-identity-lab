# 0001 Separate lab tenant

Problem: I need a place to practice identity governance without touching any employer or client tenant.
Choice: New tenant from an Azure free account, on its own .onmicrosoft.com domain, with made-up users only. Entra ID Free tier for Phase 1. Paid trials start only when a phase needs them.
What broke: Nothing yet.
Rollback: Not applicable. The tenant holds no real data and can be deleted.
Result: Tenant created. Security defaults confirmed on.
