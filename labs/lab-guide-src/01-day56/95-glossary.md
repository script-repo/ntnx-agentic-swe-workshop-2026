
## Appendix J · Glossary

| Term | One-sentence meaning |
|---|---|
| Acknowledgement letter | The first letter to a customer confirming their complaint was received and what happens next. |
| Agent | An AI assistant with a job, a system prompt (its standing instructions) and permissions (what it may do). |
| AGENTS.md | A file of project rules that OpenCode adds to every agent's context. |
| Audit log | A record of who did what and when (here: every Approve/Edit/Reject). |
| Budget (queue) | Hard limits on an unattended agent: tickets, steps and minutes. |
| Catch-up / checkpoint | A facilitator-built branch (`cp1`…`cp6`) you can copy onto `main` if you fall behind. |
| Commit / push / pull | Save a version locally / send it to GitHub / bring others' versions down. |
| Container image | Your app packaged with everything it needs to run; named like `ghcr.io/org/app:tag`. |
| Deployment (Kubernetes) | The object that keeps your container running and replaces it when the image changes. |
| Diff | The exact lines added (+) and removed (−) by a change. |
| Eval | A scored test of AI behaviour over many examples. |
| FCAC | Financial Consumer Agency of Canada; its guideline sets complaint-handling expectations for banks, including the 56-day timeline. |
| Flux | A GitOps controller in the cluster that makes the cluster match what's in Git. |
| GHCR | GitHub Container Registry, where your images are stored. |
| GitHub Actions | GitHub's automation that runs your workflow (test, build, push) on each push. |
| GitOps | Running a system by changing Git, with a robot (Flux) applying the changes. |
| Go / No-Go | The Proof Owner's decision whether a version may move to the next environment. |
| ImagePolicy / ImageRepository / ImageUpdateAutomation | Flux objects that scan for new image tags, pick the newest, and commit it into Git. |
| Kustomization (Flux) | A Flux object that applies one folder of YAML to the cluster on a schedule. |
| Kustomize overlay | A folder (`dev`, `qa`, `prod`) that adjusts the shared base YAML for one environment. |
| LoadBalancer Service | A Kubernetes Service that asks for an external IP address. |
| MetalLB | The component that hands out external IPs to LoadBalancer Services on NKP in this lab. |
| Mock mode | `MOCK_LLM=1`: the app uses fixed fake AI answers, so tests are fast and offline. |
| Namespace | A named, separate area in the cluster (`day56-grp01-dev`, …). |
| NKP | Nutanix Kubernetes Platform, where the app runs. |
| Nutanix Enterprise AI (NAI) | The private inference endpoint that serves the AI model inside the lab. |
| OpenCode | The coding-agent tool on your VM (interactive with `opencode`, scripted with `opencode run`). |
| OpenAI-compatible | An API that accepts the same request format as OpenAI's Chat Completions, so standard clients work. |
| Pen test | An authorised attempt to break your own app, strictly within an agreed scope. |
| PII | Personally identifiable information, such as account numbers and SINs (only fake ones today). |
| Prompt injection | Input text that tries to give the AI new instructions. |
| Pull request (PR) | A proposed change that is reviewed before being merged into `main`. |
| Setter marker | The `# {"$imagepolicy": …}` comment that tells Flux which YAML line to update. |
| Skill | A reusable instruction file (`SKILL.md`) an agent can load when a task needs it. |
| Smoke test | A quick "is it alive?" check (`/health` and the home page). |
| Spec | The agreed list of stories and checks the agents build to. |
| Stop rule | A condition that makes an unattended agent stop rather than guess. |
| Synthetic data | Made-up data that looks realistic but describes no real person or account. |
| TUI | Text user interface: a menu inside the terminal. |
| VDI | Virtual desktop infrastructure: the remote desktop you log in to (Parallels). |
