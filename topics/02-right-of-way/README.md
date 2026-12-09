# Right-of-Way, Right Now · Vegetation Triage
Workshop Topic 02. Agents turn synthetic patrol notes into a ranked draft list that a human reviews. There is no dispatch, real asset data, safety decision or production auth. The K3s rehearsal and live NKP/NAI validation are separate.

## Start here
- Use the repository topic picker with `--topic 02`; work in your staged team repository.
- Labs: [0](labs/prompt-sheets/lab-0.md), [1](labs/prompt-sheets/lab-1.md), [2](labs/prompt-sheets/lab-2.md), [3](labs/prompt-sheets/lab-3.md), [3B](labs/prompt-sheets/lab-3b.md), [4](labs/prompt-sheets/lab-4.md), [5](labs/prompt-sheets/lab-5.md), [6](labs/prompt-sheets/lab-6.md).
- Starter: `python -m unittest discover -s tests -v`, then `python -m app.main` and open port 8000.
- In a clean staged checkout, use `scripts/catch-up.sh cp1-spec APPLY` or `scripts/catch-up.sh cp2-mvp APPLY` to copy reference checkpoints locally (never pushes). Commit approved work yourself between checkpoints.
- `INFERENCE_MODE=mock` is the default for rehearsal. Live NAI needs an explicit setting and credentials supplied by the facilitator. Never put them in Git.
- Demo SQLite persists across restarts in the same pod only; `emptyDir` resets with pod replacement. No production data.
