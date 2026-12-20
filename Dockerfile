# ngo.us apex landing page: static files served by unprivileged NGINX on port 8080.
FROM nginxinc/nginx-unprivileged:stable-alpine

LABEL org.opencontainers.image.title="ngo-pdnr-apex-landing" \
      org.opencontainers.image.description="Static notice page for the ngo.us apex: shared namespace and abuse contact" \
      org.opencontainers.image.source="https://github.com/ngo-us/ngo-pdnr-apex-landing" \
      org.opencontainers.image.licenses="MIT"

COPY --chown=101:101 nginx/default.conf /etc/nginx/conf.d/default.conf
COPY --chown=101:101 site/ /usr/share/nginx/html/

USER 101
EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=3s --retries=3 \
  CMD wget -q -O /dev/null http://127.0.0.1:8080/health || exit 1
