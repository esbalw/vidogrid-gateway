FROM rust:1.98-bookworm AS solver
ARG CFSOLVE_COMMIT=044267b64ebf52c35fd0e8d1779e701b4d8a45cc
RUN apt-get update && apt-get install -y --no-install-recommends \
      git cmake clang libclang-dev pkg-config libssl-dev ca-certificates perl \
    && rm -rf /var/lib/apt/lists/*
RUN git clone https://github.com/chris124567/cfsolve.git /src/cfsolve \
    && git -C /src/cfsolve checkout "$CFSOLVE_COMMIT"
WORKDIR /src/cfsolve
RUN cargo build --release --bin challenge

FROM node:22-bookworm-slim
WORKDIR /app
RUN apt-get update && apt-get install -y --no-install-recommends \
      chromium ca-certificates fonts-liberation \
    && rm -rf /var/lib/apt/lists/*
ENV NODE_ENV=production \
    HOST=0.0.0.0 \
    PORT=8188 \
    DATA_DIR=/data \
    CHROME_PATH=/usr/bin/chromium \
    TURNSTILE_HEADLESS=1 \
    TURNSTILE_NET=direct \
    TURNSTILE_SOLVER_CMD=/usr/local/bin/cfsolve-turnstile \
    TURNSTILE_SOLVER_TIMEOUT_MS=180000
COPY package.json package-lock.json ./
RUN npm ci --omit=dev
COPY src ./src
COPY docker/cfsolve-turnstile.sh /usr/local/bin/cfsolve-turnstile
COPY --from=solver /src/cfsolve/target/release/challenge /usr/local/bin/challenge
COPY --from=solver /src/cfsolve/profiles /opt/cfsolve/profiles
RUN chmod +x /usr/local/bin/cfsolve-turnstile /usr/local/bin/challenge \
    && mkdir -p /data
VOLUME ["/data"]
EXPOSE 8188
CMD ["node", "/app/src/server.js"]
