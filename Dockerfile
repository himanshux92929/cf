# ============================================================
# Hugging Face Space — CF Clearance Scraper
# Built from source: github.com/ZFC-Digital/cf-clearance-scraper
# Entrypoint: node src/index.js  (per package.json "start" script)
# ============================================================

# Debian-based Node image that supports Puppeteer/Chrome deps
FROM node:20-bookworm-slim

# ── System dependencies + Chromium ───────────────────────────
RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    curl \
    wget \
    gnupg \
    ca-certificates \
    xvfb \
    xauth \
    dbus \
    fonts-liberation \
    fonts-noto-color-emoji \
    libasound2 \
    libatk-bridge2.0-0 \
    libatk1.0-0 \
    libcairo2 \
    libcups2 \
    libdbus-1-3 \
    libdrm2 \
    libgbm1 \
    libglib2.0-0 \
    libgtk-3-0 \
    libnspr4 \
    libnss3 \
    libpango-1.0-0 \
    libpangocairo-1.0-0 \
    libx11-6 \
    libx11-xcb1 \
    libxcb1 \
    libxcomposite1 \
    libxcursor1 \
    libxdamage1 \
    libxext6 \
    libxfixes3 \
    libxi6 \
    libxkbcommon0 \
    libxrandr2 \
    libxrender1 \
    libxss1 \
    libxtst6 \
    lsb-release \
    procps \
    chromium \
    && rm -rf /var/lib/apt/lists/*

# ── Clone the project ────────────────────────────────────────
WORKDIR /app
RUN git clone https://github.com/ZFC-Digital/cf-clearance-scraper.git . \
    && npm install --omit=dev

# ── Environment variables ────────────────────────────────────
ENV PORT=3000
ENV browserLimit=20
ENV timeOut=60000
# Skip Puppeteer bundled Chromium — we use the system one installed above
ENV PUPPETEER_SKIP_CHROMIUM_DOWNLOAD=true
ENV PUPPETEER_CACHE_DIR=/app/.cache/puppeteer
# Point puppeteer-real-browser at the system Chromium binary
ENV CHROME_PATH=/usr/bin/chromium
ENV CHROMIUM_PATH=/usr/bin/chromium
ENV DISPLAY=:99

# ── Expose the service port ──────────────────────────────────
EXPOSE 3000

# ── Hugging Face runs containers as UID 1000 ─────────────────
# node:20-bookworm-slim already ships with user "node" (uid=1000, gid=1000)
RUN mkdir -p /app/.cache/puppeteer /tmp/.X11-unix && \
    chmod 1777 /tmp/.X11-unix && \
    chown -R node:node /app

USER node

# ── Start Xvfb + the Node service ───────────────────────────
# Xvfb is needed because puppeteer-real-browser requires a virtual display.
CMD Xvfb :99 -screen 0 1280x720x24 -ac +extension GLX +render -noreset & \
    sleep 2 && \
    node src/index.js
