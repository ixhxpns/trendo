FROM python:3.12-slim

WORKDIR /app

# 1) Add Google’s signing key & repo
RUN set -eux; \
    apt-get update && \
    apt-get install -y --no-install-recommends \
      wget curl gnupg ca-certificates unzip; \
    wget -q -O - https://dl.google.com/linux/linux_signing_key.pub \
      | apt-key add -; \
    echo "deb [arch=amd64] http://dl.google.com/linux/chrome/deb/ stable main" \
      > /etc/apt/sources.list.d/google-chrome.list

# 2) Install the latest stable Chrome
RUN apt-get update && \
    apt-get install -y --no-install-recommends google-chrome-stable && \
    rm -rf /var/lib/apt/lists/*

# … далі без змін …
