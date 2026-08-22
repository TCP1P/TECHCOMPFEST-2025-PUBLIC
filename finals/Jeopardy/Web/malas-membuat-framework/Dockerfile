FROM golang:1.22-bookworm AS web-builder
RUN apt-get update \
    && apt-get install -y --no-install-recommends unzip \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /source
COPY dist/challenge-files.zip /tmp/challenge-files.zip
RUN unzip /tmp/challenge-files.zip -d /source \
    && go build -o /out/challenge-web main.go

FROM node:22-bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive \
    PLAYWRIGHT_BROWSERS_PATH=/opt/playwright

RUN apt-get update \
    && apt-get install -y --no-install-recommends nginx python3 python3-venv unzip \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /opt/challenge
COPY dist/challenge-files.zip /tmp/challenge-files.zip
RUN unzip /tmp/challenge-files.zip -d /opt/challenge \
    && rm /tmp/challenge-files.zip \
    && sed -i 's/bot_domain = "bot"/bot_domain = "127.0.0.1"/' proxy.py \
    && cd bot \
    && npm install --omit=dev \
    && npx playwright install --with-deps chromium \
    && python3 -m venv /opt/mitmproxy \
    && /opt/mitmproxy/bin/pip install --no-cache-dir 'mitmproxy==10.3.1'

RUN mkdir -p /opt/challenge/bot/extensions

COPY --from=web-builder /out/challenge-web /opt/challenge/challenge-web
COPY rsctf-nginx.conf /etc/nginx/nginx.conf
COPY rsctf-start.sh /usr/local/bin/rsctf-start.sh

EXPOSE 8000
CMD ["bash", "/usr/local/bin/rsctf-start.sh"]
