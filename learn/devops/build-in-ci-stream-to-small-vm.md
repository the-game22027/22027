# Build in CI, stream to a small VM
> Build the Docker image on the CI runner, stream it over SSH (`docker save | gzip | ssh docker load`), and recreate only the changed container.

**Problem:** Building TypeScript and `npm ci` directly on a 1 GB RAM free-tier VM thrashes swap, risks OOMing the live database, and slows every deploy.
**How:**
- Trigger the deploy workflow only on `push` to `main` (never `pull_request`), with `cancel-in-progress: false` so two deploys never collide.
- Build the image on the larger CI runner, tag the VM's old image as `:previous` for fast rollback, then pipe `docker save | gzip -1` over SSH into `gunzip | docker load` — no container registry credentials to rotate.
- Run `docker compose up -d --no-build` so Postgres, Redis, and Caddy stay untouched while only the `backend` container swaps and runs `prisma migrate deploy` on boot.
- Verify the public HTTPS `/health/ready` endpoint before marking the workflow green.

**In our code:** [.github/workflows/deploy-azure.yml](../../.github/workflows/deploy-azure.yml), [infra/azure/docker-compose.cloud.yml](../../infra/azure/docker-compose.cloud.yml), [apps/backend/scripts/start-cloud.mts](../../apps/backend/scripts/start-cloud.mts).
**Watch out:**
- Pin the VM's real SSH host key (`StrictHostKeyChecking=yes` with `AZURE_VM_KNOWN_HOSTS`) and clean up the temporary key file in an `if: always()` step.
- Prune dangling images (`docker image prune -f`) after each deploy or repeated `docker load` calls will slowly fill the VM disk.

**Check yourself:** Why set `concurrency.cancel-in-progress: false` on a deploy workflow when CI test workflows use `true`?
<details><summary>Answer</summary>Cancelling an old test run saves minutes with no side effects, whereas killing a deploy mid-transfer or mid-migration can leave the server in an inconsistent state; queuing ensures deploys finish cleanly in order.</details>
