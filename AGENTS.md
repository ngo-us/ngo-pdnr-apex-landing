# AGENTS.md

Guidance for AI coding agents working in this repository.

## Purpose

A static notice page for the `ngo.us` apex. Keep it minimal: no JavaScript, no build step, no external assets, no tracking.

## Invariants (do not break)

- Every path returns the landing page with HTTP 200, except the files listed in `README.md`.
- Every response sends `X-Robots-Tag: noindex, nofollow, noarchive`; `index.html` keeps its `robots` meta tag.
- The abuse contact is `abuse@nic.ngo.us`. If it changes, update `site/index.html`, `site/index.md`, `site/llms.txt` and `site/.well-known/security.txt` together.
- `security.txt` must follow RFC 9116: exactly one `Expires` field (ISO 8601, in the future) and at least one `Contact` field.
- The CSP forbids scripts. Do not add `<script>` tags or third-party resources.
- The container runs as uid 101 on a read-only filesystem; only `/tmp` is writable.

## Verify a change

```bash
docker compose -f docker-compose.yml -f docker-compose.local.yml up -d --build
curl -sI http://localhost:8080/any/path | grep -i x-robots-tag      # noindex header
curl -s  http://localhost:8080/.well-known/security.txt              # RFC 9116 file
curl -s  -H 'Accept: text/markdown' http://localhost:8080/           # Markdown version
curl -s  -o /dev/null -w '%{http_code}\n' -X POST http://localhost:8080/   # 405
docker compose down
```
