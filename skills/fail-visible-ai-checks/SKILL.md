---
name: fail-visible-ai-checks
description: "The failure-visibility contract for any LLM-backed automated check (document classification, data validation, content moderation): fail open for the end user, never silently. Use when adding or debugging an AI-backed check, when \"gibberish passes as valid\", when a check \"works in tests but not in the app\", when a missing or revoked API key makes every check pass, or before writing any catch block around an LLM API call (Gemini, OpenAI, Anthropic, any provider)."
allowed-tools: Bash, Read, Grep, Edit
---

# Fail-visible AI checks - fail open, never silently

The canonical bug this skill exists to prevent:
an OCR classification check runs on every uploaded document, the provider API key is missing from the environment, and a blanket `catch` around the LLM call swallows the error and returns "pass".
Every upload - including gibberish - now passes as valid.
No log, no database record, and the reviewer UI looks identical to "never checked".
All unit tests stay green because the LLM is mocked.
Permanent misconfiguration has become a silent per-request pass.

Apply this contract to every LLM-backed automated check: document classification, data validation, content moderation, extraction sanity checks - any place a model's verdict gates or annotates user-submitted content.

## The contract

1. **Fail open for the end user, but record every failure.**
   A provider outage must never block a submission.
   But every failed check must write a `check_error` state (error message + timestamp columns, or equivalent) so a pass-by-outage is visible, not invisible.
2. **Surface a visible "check could not run" state to staff/reviewers.**
   The reviewer UI must render a distinct state (e.g. an amber "The automated check did not run" banner) for `check_error`.
   If failed and never-checked look the same on screen, the bug survives forever.
3. **Type configuration errors separately from transient errors.**
   A typed `ConfigError` covers a missing key AND auth-shaped HTTP failures (400/401/403 - a revoked or mangled key often returns 400, not a missing-key throw).
   Log `MISCONFIGURED` distinctly from transient wording; a misconfiguration recurring forever mislabelled "transient" is how the canonical bug survives review.
   Keep the error types distinct per check module - a shared base class lets one module's catch swallow another's failure.
4. **Make the failure recorder atomic - never read-then-write.**
   A transient failure re-checking the SAME input must not destroy an existing verdict; a NEW input resets automated columns only.
   Do it in one atomic statement (e.g. `INSERT ... ON CONFLICT DO UPDATE`); a read-then-write recorder has a TOCTOU race that can reset a just-written verdict.
   Also handle delete-then-reupload: deleting an input must reset its verification row fail-closed, or a re-upload under the same filename inherits the deleted file's verdict.
5. **Automation never touches manual-override columns.**
   Keep manual rulings in `manual_*` columns (or equivalent) that no automated path writes; manual rulings outrank every automated result.
   Enforce with a type-level or lint check, not convention alone.
6. **Label automated output "checks passed", never "verified".**
   Only a human action produces "verified".
   Under a manual ruling, suppress the "result from last successful check" note.
7. **Persist results at check time.**
   "The review screen will recompute on open" is false in most systems - the read path is read-only.
   Record both successes and failures when the check runs.
8. **Redact but keep diagnostics.**
   Server log gets a truncated slice (~200 chars) of the failing provider response with secrets redacted (e.g. `key=[^&\s]*`); the database and reviewer surface get the sanitised message only.
9. **Probe configuration before doing expensive work.**
   Check the key/config before downloading a multi-MB file from storage - otherwise every request wastes bandwidth while the environment is broken.

## Provider notes

The contract is provider-agnostic - Gemini, OpenAI, Anthropic, or any LLM API.
Centralise the transport (key parsing, HTTP call, auth-failure classification, redaction) in ONE shared module per codebase and inject it per check; keep the prompt and result coercion per check.
Normalise key parsing (trim, strip quotes) identically in every env source - `.env` files and process env drift apart.

## Verifying it

Unit tests prove handling, not wiring - the canonical incident's tests were all green with the provider mocked.
Prove it live: remove the key from the local env (backed up), restart the service, submit through the real user flow, and confirm the visible "check could not run" state appears to reviewers - then restore.
