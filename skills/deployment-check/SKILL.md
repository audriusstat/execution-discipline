---
name: deployment-check
description: >
  Deployment integrity verification — run this skill automatically after ANY change
  touching Dockerfile, docker-compose.yml, docker-compose.*.yml, .env files, environment
  config, deployment scripts, CI/CD config, or any file that affects how the app is
  built or run. Use whenever the user says: deploy, deployment, docker, compose,
  dockerfile, production, ship, release, container, build image, push to registry,
  staging, go live, or "ready to deploy". Also trigger when declaring a task "done"
  if any deployment-related file was modified — even if the user never said "deploy".
  Do not skip this skill just because the change seems small; a one-line env change
  can break a production deployment.
---

# Deployment Check

*Triggers automatically when relevant; invoke directly with `/deployment-check` or ask, e.g. "check the deployment".*

You've been invoked because a change touched deployment-sensitive files. Before declaring
the task done, run through all four checks below in order. If anything fails, fix it and
re-run that check (and any downstream checks) until it passes, then show the user proof.

---

## Step 0 — Orient yourself

Before running checks, answer these questions by reading the project files:

1. **Compose file location** — look for `docker-compose.yml`, `docker-compose.yaml`,
   `docker-compose.prod.yml`, etc. in the project root and subdirectories.
2. **Health endpoint** — check `docker-compose.yml` for `healthcheck:` stanzas,
   README for a `/health`, `/status`, or `/ping` route, or any framework-specific
   health URL. If none exists, run the other checks and name the missing
   health check in the final summary as not verified.
3. **Services to check** — list all services defined in the compose file.
4. **Secret patterns** — collect any known env var names from `.env.example`,
   `docker-compose.yml`, or README that should never appear in output (e.g., passwords,
   API keys, tokens, secrets).

---

## Check 1 — Docker build

```bash
set -o pipefail   # otherwise $? is tee's status and is always 0
docker build . 2>&1 | tee /tmp/docker-build-output.txt
echo "Exit code: $?"
```

If a specific Dockerfile path or build context is used in the compose file, mirror that:
```bash
docker build -f path/to/Dockerfile ./context 2>&1 | tee /tmp/docker-build-output.txt
```

**Pass criteria:**
- Exit code 0
- No lines containing `ERROR`, `failed`, or `error:` (case-insensitive) in the output
  (ignore expected strings like "Successfully built")

**On failure:** Read the error, fix the root cause in the Dockerfile or build context,
then re-run Check 1. Don't proceed to Check 2 until this passes.

**Show proof:** Print the last 10 lines of build output + the exit code.

---

## Check 2 — Compose up and container log inspection

```bash
# Bring up all services in detached mode
docker compose up -d 2>&1 | tee /tmp/compose-up-output.txt

# Wait for containers to stabilise (adjust if healthchecks have longer intervals)
sleep 5

# Capture logs from all services
docker compose logs --no-color 2>&1 | tee /tmp/compose-logs.txt

# Check container statuses
docker compose ps
```

**Pass criteria:**
- All services show status `running` or `healthy` in `docker compose ps`
- No lines in logs matching: `Error`, `FATAL`, `panic`, `exception`, `Connection refused`,
  `failed to connect`, `OOMKilled`, `Exiting`, `exited with code [^0]`
  (use case-insensitive grep — false positives in application debug logs are OK to note
  but not to fail on if the service is running)

**On failure:**
- Check which service failed: `docker compose ps` and `docker compose logs <service>`
- Fix the root cause (config, missing env var, port conflict, etc.)
- Run `docker compose down` then re-run Check 2 from the top

**Show proof:** Print `docker compose ps` output.

---

## Check 3 — Health endpoint returns 200

Use the endpoint discovered in Step 0. The default port is typically mapped in the
compose file under `ports:`.

```bash
# Wait a moment for the app to fully start
sleep 3

# Replace HOST, PORT, and PATH with discovered values
curl -s -o /dev/null -w "%{http_code}" http://localhost:<PORT>/<health-path>
```

**Pass criteria:** HTTP status code is `200`.

**On failure:**
- Check if the container is actually running: `docker compose ps`
- Check logs for startup errors: `docker compose logs <service> --tail 50`
- If the app needs more startup time, retry up to 3 times with `sleep 5` between attempts
- Fix the root cause, restart with `docker compose restart <service>`, re-run Check 3

**Show proof:** Print the curl command used and the status code returned.

If no health endpoint exists: note this explicitly in the final summary.

---

## Check 4 — Secrets and .env leak detection

This check has three parts.

### 4a — Build output scan
```bash
command grep -a -c -iE "(password|secret|api.?key|token|private.?key|auth.?key)\s*[:=]\s*\S+" \
  /tmp/docker-build-output.txt /tmp/compose-logs.txt
```
Pass: both files listed, each with count 0. A missing file prints an error, not a
count — that means the scan did not run.

### 4b — Committed files scan
Check whether any `.env` files (not `.env.example`) are tracked by git:
```bash
git ls-files | command grep -a -E '(^|/)\.env($|\.)' | command grep -a -c -v -E '\.(example|sample|template)$'
```
A count above 0 is a **hard failure** — `.env` files must not be committed
(drop `-c` to list them).

Also scan recently modified files for hardcoded secrets:
```bash
echo "files: $(git diff HEAD --name-only --diff-filter=d --relative | wc -l)"   # 0 = nothing scanned, not a pass
git diff HEAD --name-only -z --diff-filter=d --relative | xargs -0 /usr/bin/grep -a -c -iE \
  "(password|secret|api.?key|private.?key)[[:space:]]*[:=][[:space:]]*['\"][^'\"]{8,}" /dev/null
```
Pass: every changed file is listed with count 0. If the change is already
committed, replace `HEAD` with the base branch.

### 4c — Docker image layer scan
```bash
# Count secret-like strings baked into the layers of every compose image
imgs=($(docker compose images -q))
echo "images: ${#imgs[@]}"   # 0 = scan did not run, not a pass
for img in "${imgs[@]}"; do
  echo "$img: $(docker history --no-trunc "$img" | command grep -a -c -iE '(password|secret|api.?key|token)')"
done
```

**Pass criteria:**
- 4a: No matches in build output or logs
- 4b: No `.env` files in git index; no hardcoded secrets in modified files
- 4c: No secret-like strings in image history

**On failure:**
- 4a/4c: Identify the source (Dockerfile ARG/ENV, app startup log, etc.) and remove
  the value from the image build chain. Secrets should come from runtime env, not image layers.
- 4b `.env` committed: Run `git rm --cached .env`, add to `.gitignore`, amend or new commit.
  Rotate the secret immediately — it's now in git history.

**Show proof:** Print the output of each scan command.

---

## Final Summary

After all checks pass, report to the user:

```
✅ Deployment Check — All Clear

Check 1 · docker build          PASSED  (exit 0)
Check 2 · compose up / logs     PASSED  (all services running)
Check 3 · health endpoint       PASSED  (HTTP 200 at <url>)
Check 4 · secrets scan          PASSED  (no leaks detected)

Safe to ship.
```

If any check was skipped (e.g., no health endpoint), say so explicitly with the reason.
If you couldn't run Docker checks (e.g., Docker not installed or not available in this
environment), say so and list which checks were skipped — don't silently pass them.
