# 0012 CA003: MFA for all users, pilot first

Status: On since 2026-12-18 for all users. Scope confirmed from the exported policy on 2026-12-21: include All users, exclude SG-BreakGlass only.

Problem: CA002 protects admins, but ordinary users could still sign in with a password alone. Microsoft recommends a baseline policy that requires MFA for all users on all resources.
Choice: CA003-All-RequireMFA. Authentication strength: Multifactor authentication. All resources. Exclude SG-BreakGlass.
  - Stages: report-only for SG-CA-Pilot (two HR and Sales users), then all users and On the same day. The pilot was a brief targeting check, not an observation period.
  - Why stages: a policy that hits everyone at once can lock out people who haven't registered MFA yet. A pilot group shows what will happen with low impact.
What broke: The pilot user's first sign-ins came only minutes after the policy was created and showed "Not applicable" on the Report-only tab. New policies can take a few minutes to take effect. What If confirmed the policy targets the pilot user correctly.
Checks planned before widening to all users:
  - Check that test users can register MFA when prompted. In a real organization, run an MFA registration campaign first, and use Temporary Access Pass for people without a phone.
  - Keep SG-BreakGlass excluded.
Decision to switch On early: In a real organization, CA003 would stay in report-only for all users until sign-in data showed everyone had MFA registered. This lab has no real users, only test accounts controlled by the builder, so the report-only period was cut short and the policy turned On. The safeguard that matters, excluding SG-BreakGlass, stayed in place.
Rollback: Set CA003 to Off or Report-only.
Result: What If on 2026-12-18: CA003 applies to the pilot user (report-only). Emergency access account: 0 policies apply.
