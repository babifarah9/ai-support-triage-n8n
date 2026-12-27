# AI Support Triage — n8n + Groq

Automate B2B customer-support intake with a webhook, **Groq GPT-OSS 20B**, deterministic JavaScript routing, and n8n Data Tables. Incoming messages are classified, enriched with identifiers, and routed either to their intended team or a **Human Review** queue.

> **Status:** Example workflow for learning and prototyping. The workflow is statically checked, but has **not been independently end-to-end tested after import into a fresh n8n instance**. Before real-world use, configure authentication, error handling, privacy controls, and operational monitoring.

## Features

- Accept `POST` JSON with `message_id`, `source`, and `raw_message`.
- Single LLM call: category, priority, model-estimated confidence, issue summary, identifiers, and urgency signal.
- Strict JSON schema with five categories: Bug Report, Feature Request, Billing Issue, Technical Question, and Incident/Outage.
- Deterministic routing to Engineering, Product, Billing, IT/Security, or Incident Response.
- Human review when confidence is below 0.70, the LLM result is invalid, the request is classified as an incident, or a recognized billing discrepancy exceeds $500.
- One Data Table for all records and another for pending human reviews; `message_id` upserts prevent duplicate test records.

## Architecture

```mermaid
flowchart TD
    A[Incoming POST webhook] --> B[Groq GPT-OSS 20B / structured JSON]
    B --> C[JavaScript validation / routing / escalation]
    C --> D[(Support Records Data Table)]
    D --> E{Human review required?}
    E -- Yes --> F[(Human Review Data Table)]
    E -- No --> G[Complete]
```

The LLM interprets unstructured language; the code node makes the operational routing decisions.

## Quick start

1. Install a recent self-hosted n8n edition with **Data Tables**, Webhook, HTTP Request, Code, and IF nodes.
2. Import [the workflow JSON](workflow/AI_Support_Triage_Groq.json) into your n8n workspace.
3. Create `Support_Triage_Records` and `Support_Human_Review_Queue` with the columns in [SETUP.md](SETUP.md).
4. Open **Groq - Classify and Enrich** and select a Header Auth credential with header name `Authorization` and value `Bearer <YOUR_GROQ_API_KEY>`. Restrict permitted domains to `api.groq.com` when possible.
5. In **Save All Support Requests** and **Save Human Review Queue**, select the corresponding Data Tables. Imported JSON intentionally has **no table IDs or credentials**.
6. Confirm the IF node compares the **string** `ESCALATE`, using its **True** branch to save in Human Review.
7. In the Webhook node click **Listen for test event**, then send:

```bash
curl -X POST http://localhost:5678/webhook-test/support-triage-intake \
  -H 'Content-Type: application/json' \
  -d '{"message_id":"EX-001","source":"Web Form","raw_message":"Our admin cannot access the usage settings page; the browser shows HTTP 403."}'
```

8. Inspect the master record, then submit a multi-user incident and confirm it appears in Human Review. Publish only after successful tests. The published URL uses `/webhook/support-triage-intake`.

## Test inputs

[Five new synthetic examples](examples/sample_requests.json) are provided, along with a [shell test runner](examples/test_webhook.sh). To use the shell runner, install `jq` and supply the production webhook URL as an optional argument.

## Limitations and security

- The webhook is **unauthenticated by default**. Never expose it directly to the internet for real customer traffic.
- Groq is an external processor. Review data-processing agreements, privacy requirements, and retention policies before submitting real messages.
- The model's confidence estimate is **not calibrated**; use a labeled evaluation set to assess selective routing accuracy.
- Billing discrepancy parsing handles a narrow explicit "charge of $X" / "contract rate is $Y" format, not every invoice format.
- API provider failures currently stop execution. Add retry/backoff, timeout handling, a manual-intake fallback, and alerting for production.
- Example Data Table fields are strings for portability; `record_json` retains the typed full record.
- Do not commit API keys, customer records, or execution logs.

## License

This repository's original workflow template, scripts, and documentation are licensed under the [MIT License](LICENSE) — Copyright (c) 2026 Bassem Abi-Farah. MIT allows reuse, modification, redistribution, and commercial use provided the copyright and license notice are retained. n8n itself and third-party services remain subject to their respective licenses and terms; review n8n's Sustainable Use License for hosted or commercial deployments.

## Attribution

Independent example implementation for general B2B customer support automation. No proprietary assessment data or real customer messages are included.
