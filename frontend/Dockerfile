FROM node:22-bookworm-slim AS builder

WORKDIR /app

# hadolint ignore=DL3022
COPY --from=upstream /package.json /yarn.lock ./
RUN yarn install --frozen-lockfile
# hadolint ignore=DL3022
COPY --from=upstream / .

# Use Docker DNS for server-side requests and the public URL in browsers.
RUN node -e 'const fs = require("fs"); const p = "src/config/api.ts"; const s = fs.readFileSync(p, "utf8"); const old = "const API_BASE = new URL(process.env.NEXT_PUBLIC_API_URL)"; if (!s.includes(old)) throw new Error("Upstream API config changed"); fs.writeFileSync(p, s.replace(old, "const API_BASE = new URL(typeof window === \"undefined\" ? (process.env.INTERNAL_API_URL || process.env.NEXT_PUBLIC_API_URL) : process.env.NEXT_PUBLIC_API_URL)"));'

ARG NEXT_PUBLIC_API_URL
ENV NEXT_PUBLIC_API_URL=${NEXT_PUBLIC_API_URL}
ENV NEXT_TELEMETRY_DISABLED=1

RUN yarn build

FROM node:22-bookworm-slim

WORKDIR /app

COPY --from=builder --chown=node:node /app ./

USER node
EXPOSE 3080
CMD ["yarn", "start", "--hostname", "0.0.0.0", "--port", "3080"]
