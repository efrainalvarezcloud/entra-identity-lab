# 0004 Test users created in bulk

Problem: Policies need a realistic set of users to target and test.
Choice: 8 made-up users across IT, HR and Sales, created with Entra Bulk create from Microsoft's CSV template. Department and job title filled in. Usage location set to US so licenses can be assigned later.
What broke: The first three uploads failed for every row with "password does not comply with password complexity requirements." Entra requires 3 of 4 character types (upper, lower, number, symbol). The initial password didn't meet that.
Fix: Generated a 20-character password with all four types and no commas or quotes, which would break the CSV.
Rollback: Users > Bulk operations > Bulk delete, or delete each user.
Result: 8 users created. The CSV is kept out of the repo because it holds the initial password.
Lesson: Read the bulk operation results file first. It gives the exact failure reason for each row.
