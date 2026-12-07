ARG BASE_IMAGE
FROM ${BASE_IMAGE}
USER root
COPY patch.mjs /tmp/csp-fix/patch.mjs
COPY fix.mjs /tmp/csp-fix/fix.mjs
RUN node /tmp/csp-fix/fix.mjs /app && rm -rf /tmp/csp-fix
USER node
