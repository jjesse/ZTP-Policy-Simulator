FROM node:20-alpine

WORKDIR /app

COPY package.json package-lock.json ./
RUN --mount=type=secret,id=ca_cert,target=/tmp/ca.pem \
    sh -c 'if [ -s /tmp/ca.pem ]; then export NODE_EXTRA_CA_CERTS=/tmp/ca.pem; fi; npm ci --omit=dev'

COPY server.js ./
COPY src ./src
COPY public ./public

# Pre-create data directory owned by `node` so mounted volumes inherit non-root ownership.
RUN mkdir -p /home/node/ZTP-Policy-Simulator && chown -R node:node /home/node/ZTP-Policy-Simulator

ENV HOST=0.0.0.0 \
    PORT=8787 \
    NO_OPEN=1 \
    NODE_OPTIONS="--max-old-space-size=3072"

EXPOSE 8787

USER node

CMD ["node", "server.js"]
