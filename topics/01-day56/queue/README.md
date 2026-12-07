# queue/ - Lab 6 tickets
Spec Owner writes tickets (format: queue-protocol skill). `scripts/run-queue.sh` works every ticket whose
front matter says `status: queued`, in file-name order, max 3 per run. Each success becomes a PR to main.
Run logs go to `queue/runs/` (untracked); the Pipeline Owner copies `queue/runs/queue-log.md` to `docs/queue-log.md` after the run.
