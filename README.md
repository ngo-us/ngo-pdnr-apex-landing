# ngo-pdnr-apex-landing

Static notice page served at the **ngo.us apex** (`https://ngo.us`). It tells visitors that `ngo.us` is a shared namespace whose names are operated independently by their registrants, and where to report abuse: **abuse@nic.ngo.us**.

The registry application itself lives at [nic.ngo.us](https://nic.ngo.us/).

## Behavior

| Request | Response |
| --- | --- |
| Any path (`/`, `/foo/bar`, `/x.php`, …) | `200` landing page (HTML) |
| Any path with `Accept: text/markdown` | `200` landing page (Markdown) |
| `/index.md` | Markdown version |
| `/llms.txt` | Short summary for LLMs and AI agents ([llmstxt.org](https://llmstxt.org/)) |
| `/.well-known/security.txt` | [RFC 9116](https://www.rfc-editor.org/rfc/rfc9116) security contact, expires 2035-12-31 |
| `/security.txt` | `301` to `/.well-known/security.txt` |
| `/robots.txt` | Disallows all crawling |
| `/health` | `200 ok` (health check) |
| Any method other than `GET`/`HEAD` | `405` |

Every response carries `X-Robots-Tag: noindex, nofollow, noarchive`, and the HTML also has a `robots` meta tag. Security headers on every response:
- a strict Content-Security-Policy (no scripts at all; only inline styles allowed)
- `X-Frame-Options: DENY`
- `X-Content-Type-Options: nosniff`
- `Referrer-Policy: no-referrer`
- `Permissions-Policy`
- `Strict-Transport-Security`

## Run

The base `docker-compose.yml` publishes no host port; a reverse proxy (Easypanel/Traefik, Caddy, …) should route to service `landing`, port `8080`, over HTTP.

Locally, add the override that publishes a host port:

```bash
docker compose -f docker-compose.yml -f docker-compose.local.yml up -d --build   # http://localhost:8080
PORT=9000 docker compose -f docker-compose.yml -f docker-compose.local.yml up -d # another host port
```

### Easypanel

Create a **Compose** service from this repo, then add a domain for `ngo.us` (and `www.ngo.us`) with service `landing`, port `8080`, protocol **HTTP**.

The container runs unprivileged NGINX (uid 101) with:
- a read-only root filesystem (only `/tmp` is writable)
- all Linux capabilities dropped and `no-new-privileges`
- memory and process limits
- a built-in health check

Put it behind your TLS-terminating proxy or CDN for `ngo.us` (and `www.ngo.us` if desired).

### Apache / LiteSpeed (DirectAdmin, cPanel)

Upload the whole repo into `public_html`. The root `.htaccess` gives the same behavior as the nginx config: every path is rewritten into `site/`, and the repo files themselves are not exposed. It needs `mod_rewrite` and `mod_headers`.

## Layout

```
site/                     static files (served as-is)
  index.html              landing page
  index.md                Markdown version
  llms.txt                AI/LLM summary
  robots.txt
  .well-known/security.txt
nginx/default.conf        routing, headers, content negotiation
Dockerfile                nginxinc/nginx-unprivileged:stable-alpine
docker-compose.yml        hardened runtime settings
```

## Editing

- The text appears in three files: `site/index.html`, `site/index.md` and `site/llms.txt`. Keep them in sync.
- `security.txt` must be renewed before it expires (2035-12-31). Update `Expires:` and redeploy.

## License

MIT. See [LICENSE](LICENSE).
