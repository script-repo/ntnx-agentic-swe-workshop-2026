# Dockerfile placeholder note

**[VERIFY]** There is deliberately no Dockerfile here: it depends on the stack your team chose in Lab 2 and on the lab's registry and base-image policy.

Ask OpenCode (Pipeline Owner reviews) to write `Dockerfile` at the repo root so that:
1. It starts from a small official base image for your stack (pin a version tag, not `latest`).
2. It copies only what the service needs and installs dependencies.
3. It runs as a **non-root** user.
4. It exposes port **8080** and honours the `PORT` environment variable.
5. It starts the service with one command and answers `GET /health` with 200.

Then agree with the facilitator how the image is built and pushed (CI job or a build helper) **[ASSUMPTION]**, and put the resulting `<REGISTRY>/<IMAGE>:<TAG>` into the overlays.

Generic outline, to adapt (comments only, not a working file):
```
# FROM <small base image for your stack>:<pinned tag>
# WORKDIR /app
# COPY <dependency manifest> ./   then install dependencies
# COPY <source> ./
# USER <non-root user>
# ENV PORT=8080
# EXPOSE 8080
# CMD [<command that starts the service>]
```
