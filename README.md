# Rasa Chatbot — Render Deployment

A minimal, working Rasa 3.6 assistant (greet / goodbye / mood check / "are you a bot")
pre-configured to build and run as a Docker web service on Render.

## Project structure
```
.
├── Dockerfile          # builds + trains the model, runs the server on $PORT
├── render.yaml         # optional Render Blueprint (one-click deploy)
├── config.yml          # NLU pipeline + dialogue policies
├── domain.yml          # intents, responses, session config
├── endpoints.yml       # action server endpoint (disabled by default)
├── credentials.yml     # REST + Socket.IO channels enabled
├── data/
│   ├── nlu.yml
│   ├── stories.yml
│   └── rules.yml
└── actions/
    └── actions.py       # template only, not active
```

## Deploy to Render

### Option A — Blueprint (fastest)
1. Push this folder to a GitHub repo.
2. In Render: **New → Blueprint**, select the repo. `render.yaml` does the rest.

### Option B — Manual
1. Push this folder to a GitHub repo.
2. In Render: **New → Web Service** → connect the repo.
3. Environment: **Docker** (Render auto-detects the `Dockerfile`).
4. Plan: Free or Starter+ (see note below on RAM).
5. Leave the build/start commands blank — the `Dockerfile` handles both.
6. Deploy.

Render sets the `PORT` env var automatically; the Dockerfile's `CMD` already
binds Rasa to it (`--port $PORT --host 0.0.0.0`), which is required —
Rasa's own default port (5005) is **not** what Render routes traffic to.

### ⚠️ Memory note
Rasa + DIET training needs more RAM than Render's **Free** tier (512MB) reliably
gives, so the build can crash with an OOM error during `rasa train`. If that
happens:
- Upgrade to the **Starter** plan (2GB+) for the build, or
- Train locally (`rasa train`) and copy the resulting `models/model.tar.gz`
  into the repo, then change the Dockerfile's `RUN rasa train ...` line to
  just `# model already included` — this skips training in the cloud
  entirely and the free tier can then just *serve* the model.

## Test locally before deploying
```bash
docker build -t rasa-bot .
docker run -e PORT=5005 -p 5005:5005 rasa-bot
```
Then in another terminal:
```bash
curl -X POST http://localhost:5005/webhooks/rest/webhook \
  -H "Content-Type: application/json" \
  -d '{"sender": "test", "message": "hello"}'
```
You should get back a JSON array with a bot reply like "Hey! How are you doing?".

## Test after deploying
```bash
curl -X POST https://<your-service>.onrender.com/webhooks/rest/webhook \
  -H "Content-Type: application/json" \
  -d '{"sender": "test", "message": "hi"}'
```

## Adding custom actions later
This bot ships with NO custom actions (keeps the deploy simple and avoids
needing a second service). To add one:
1. Write it in `actions/actions.py` and reference it in `domain.yml`.
2. Deploy a **second** Render web service running:
   `rasa run actions --port $PORT`
   (base it on the same Docker image, just change the `CMD`.)
3. Uncomment `action_endpoint` in `endpoints.yml`, pointing at that service's
   Render URL, then redeploy the main bot.
