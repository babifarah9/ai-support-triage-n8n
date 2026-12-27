# Setup — n8n + Groq

## 1. Configure the Groq credential

In the HTTP Request node **Groq - Classify and Enrich**, create or select **Header Auth**:

- Header Name: `Authorization`
- Header Value: `Bearer <YOUR_GROQ_API_KEY>`
- Allowed HTTP domains: `api.groq.com` when supported

Do not put the API key directly in the workflow JSON.

## 2. Create two n8n Data Tables

Use your n8n project's **Data tables** tab. Create these tables with **String** columns matching the workflow's exported schema:

**Support_Triage_Records**

`message_id`, `source`, `category`, `priority`, `confidence`, `identifiers_json`, `routing_destination`, `escalation_flag`, `escalation_reasons_json`, `summary`, `record_json`

**Support_Human_Review_Queue**

`message_id`, `category`, `priority`, `confidence`, `suggested_queue`, `escalation_reasons_json`, `summary`, `record_json`, `review_status`

In **Save All Support Requests** and **Save Human Review Queue**, select the correct table from the Data Table dropdown. Imported workflow JSON intentionally contains blank table IDs. Both Upsert nodes match on `message_id`.

## 3. Input message

Webhook method: POST; path: `support-triage-intake`. The payload must be JSON:

```json
{
  "message_id": "EX-001",
  "source": "Web Form",
  "raw_message": "Our admin cannot access the usage settings page; the browser shows HTTP 403."
}
```

For a local installation:

- Test webhook (click **Listen for test event** first): `http://localhost:5678/webhook-test/support-triage-intake`
- Production webhook (publish first): `http://localhost:5678/webhook/support-triage-intake`

## 4. Confirm outputs

- Bug Report → Engineering, unless otherwise escalated.
- Feature Request → Product.
- Billing Issue → Billing, unless a recognized discrepancy exceeds $500.
- Technical Question → IT/Security.
- Incident/Outage → proposed Incident Response and actual Human Review.
- Classification confidence below 0.70 and invalid LLM output → Human Review.

For incidents, verify the master table and Human Review table both contain the message ID, with `Pending Review` in the latter.

## 5. Operational caveats

This is an example workflow, not a production support service. Authentication, schema/size validation, privacy controls, timeouts, retries, monitoring, and failure fallbacks are necessary before processing real customer messages.
