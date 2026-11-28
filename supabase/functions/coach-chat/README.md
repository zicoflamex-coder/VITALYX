# Coach backend contract

Deploy a server-side Edge Function or your own API at `POST /coach/chat`.

Request:
```json
{
  "message": "I want to start walking",
  "locale": "fa",
  "context": {
    "age_band": "adult",
    "activity_level": "low",
    "approved_goal": null
  }
}
```

Response:
```json
{
  "reply": "..."
}
```

Security requirements:
- Verify Supabase JWT; derive user_id from the token, never trust a client-supplied user_id.
- Apply per-user rate limits.
- Read only the minimum required profile fields.
- Remove names, email, phone, exact birth date and other direct identifiers before sending to an AI provider.
- Never send medical records to free-tier providers without a documented privacy/legal review and explicit informed consent.
- Validate model output against a strict schema.
- Run safety rules server-side.
- Store recommendations as `proposed`; require user acceptance before activation.
- Keep provider API keys in server-side secrets only.
- Handle provider 429, timeout, malformed JSON and unavailable models.
