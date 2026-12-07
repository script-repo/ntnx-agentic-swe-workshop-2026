# deploy/: Lab 3 and Lab 4 skeleton

**[VERIFY]** Everything here is a generic skeleton with placeholders. Check API versions, ingress class, hostnames, registry and Flux layout against the **lab's Flux and NKP versions** before the workshop. Nothing here is a statement about how any product is configured.

## Placeholders to replace
| Placeholder | Meaning |
|---|---|
| `<TEAM>` | your team name (lowercase, letters and digits) |
| `<REGISTRY>/<IMAGE>:<TAG>` | where your built image is pushed |
| `<REPO_URL>` | your team's Git repository URL |
| `<INGRESS_CLASS>`, `<INGRESS_HOST>` | ingress class and a hostname for the environment **[VERIFY with facilitator]** |

## Layout
```
deploy/
  Dockerfile.placeholder.md     how to get a Dockerfile written
  k8s/base/                     Deployment, Service, Ingress (+ kustomization.yaml)
  k8s/overlays/dev|qa|prod/     one folder per environment (namespace, image tag, host)
  flux/                         GitRepository + one Flux Kustomization per environment
```
Promotion path: **feature branch, then Dev, QA, Prod.** The overlays model each environment as a directory **[ASSUMPTION; your lab may use branches or separate clusters instead]**. Promoting means a pull request that changes the image tag (and nothing else) in the next environment's overlay.

## What Flux does (generic)
Flux watches a Git repository and reconciles the cluster to match the manifests in a path. A failed reconcile reports an error you can read and fix in Git. Check the exact status commands for the lab version **[VERIFY]**.

## Done-check for Lab 3
The Dev URL passes `acceptance/smoke.sh`, and Flux reports the Dev Kustomization as ready **[VERIFY exact wording]**.
