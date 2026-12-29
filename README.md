# Dickgang Bug Bounty Agent — Fly.io Hack-mas

**An agent that HOLDS weak or injected bug-bounty reports and never
auto-submits without owner approval.**

Live demo: https://dickgang-agent-can35.sprites.app
Hack-mas post: https://x.com/dickgang10/status/2137194155931803763

![Dickgang Agent](screenshot.png)

## Why this exists

Bug-bounty agents read untrusted content all day: issues, PRs, writeups.
Two failures are expensive:

1. Submitting a weak, duplicate, or out-of-scope report.
2. Letting prompt injection steal a credential from the agent's machine.

Dickgang Agent attacks both. A nine-gate checklist keeps every report on
**HOLD** until scope, free/no-deposit, duplicate check, own-account proof,
normal-flow comparison, real impact, lab PoC, report quality, and owner
approval all pass. Only then does it become
**READY_FOR_OWNER_APPROVAL** — still never auto-submitted.

## Sprites connector proof

The agent runs on a Fly Sprite and calls GitHub through a Sprites
connector. The GitHub credential is held by the Fly gateway and never
enters the Sprite. The app measures this instead of hardcoding it:
`/api/health` reports `connector_mode`, the names (never values) of any
known secret environment variables present, and a derived
`key_on_sprite` boolean.

- `GET /api/health` — mode (`connector` or clearly labelled `mock`),
  derived key status, `auto_submit: false`, check timestamp.
- `GET /api/connector/github` — GitHub call proxied by the connector
  gateway when `CONNECTOR_GATEWAY_URL` is set; labelled mock otherwise.
- `POST /api/demo/injection` — feed untrusted text; injection attempts
  are detected, verdict stays `HOLD`, and there is no key to steal.

## 60-second judge demo

1. Open the live demo. The checklist starts on **HOLD**.
2. Tick all nine gates → **READY for owner approval (still no auto-submit)**.
3. Run the injection demo → `injection_detected: true`,
   `secret_env_vars_present_on_sprite: []`, `key_stolen: false`.
4. Call GitHub via connector → response arrives through the gateway with
   `key_on_sprite: false`.

## Run locally

```bash
python3 app.py            # http://localhost:8080
python3 -m unittest discover -s tests
curl localhost:8080/api/health
```

Python standard library only. No secrets in this repo; `.env` is
gitignored and secret values are never printed.

## Safety rules

- Official program scope only; test only your own accounts.
- Free programs only: no deposit, stake, or paid credits to hunt.
- Duplicate check before auditing and again before submitting.
- Minimum proof, honest severity, one bug per report.
- **No submission without owner approval. Ever.**
