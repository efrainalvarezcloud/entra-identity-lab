# Policies

Configuration exported as code, redacted so it's safe to publish.

| Folder | Contents | Produced by |
| --- | --- | --- |
| `conditional-access/` | One JSON file per Conditional Access policy | `scripts/Export-ConditionalAccess.ps1` |

How redaction works: group, user and role IDs are replaced with readable names (for example `group:SG-BreakGlass`, `role:Global Administrator`). Any other GUID, such as tenant or policy IDs, becomes `<ID>`. Raw exports stay in `raw/`, which Git ignores. Run `scripts/Check-Redaction.ps1` before every commit; the pre-push hook runs it automatically.
