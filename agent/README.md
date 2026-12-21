# AI agent: access review helper (Phase 5)

A small agent with its own Entra identity. It reads who holds admin roles, applies simple rules, optionally asks an AI model for a plain-English summary, and writes a report for a human to act on. It never changes the tenant.

See [SPONSOR.md](SPONSOR.md) for ownership, review cadence and kill switch, and [decisions/0006](../decisions/0006-agent-identity.md) for the design choices.

## Files

| File | Committed? | What it is |
| --- | --- | --- |
| `Invoke-AccessReviewAgent.ps1` | Yes | The agent |
| `agent.config.example.json` | Yes | Config template with placeholders |
| `agent.config.json` | No (ignored) | Your real client ID, tenant ID and thumbprint |
| `logs/` | No (ignored) | One JSON line per agent action |
| `reports/` | Yes, after review | Access review reports, display names only |

## Run it

```powershell
Copy-Item agent\agent.config.example.json agent\agent.config.json
notepad agent\agent.config.json   # fill in TenantId, ClientId, CertificateThumbprint
powershell -ExecutionPolicy Bypass -File .\agent\Invoke-AccessReviewAgent.ps1
```

## Governance built in

| Control | How |
| --- | --- |
| Own identity | App registration with a certificate; no user account, no client secret |
| Least privilege | Two read-only Graph permissions, checked at runtime. The agent refuses to run if it holds more |
| Data minimization | Only display names and role names are sent to the optional AI model |
| Prompt-injection awareness | Names are treated as data. The agent has no write permissions, so injected text can only affect the report wording, never the tenant |
| Logging | Every action goes to `logs/actions-<date>.jsonl`, and can be matched against Entra's service principal sign-in logs |
| Human in the loop | The agent recommends; a person decides |

## Guardrail test (2026-12-21)

An extra permission (`User.Read.All`) was granted on purpose. The agent refused to run and logged it:

```
Agent holds permissions beyond its allow-list: User.Read.All. Refusing to run.
{"action":"permission-check","result":"refused","detail":"Unexpected: User.Read.All"}
```

After the consent was revoked and the permission removed, it ran normally again. Details in [decisions/0006](../decisions/0006-agent-identity.md).

## AI summary with a local model

Set `AI.Endpoint` to `http://localhost:11434/v1` and `AI.Model` to an Ollama model in `agent.config.json`, and set the `AGENT_AI_API_KEY` variable to any value. The summary is optional: if the call fails, the report is still written.

Treat it as unverified. In the first run (llama3.2:3b) all three recommendations were wrong, including questioning why the break-glass accounts are permanent (see [decisions/0006](../decisions/0006-agent-identity.md)).
