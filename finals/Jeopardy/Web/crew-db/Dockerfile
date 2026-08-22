FROM python:3.12-slim-bookworm

ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

RUN apt-get update \
    && apt-get install -y --no-install-recommends mariadb-server unzip \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --create-home --shell /usr/sbin/nologin ctf

WORKDIR /app
COPY dist/challenge-files.zip /tmp/challenge-files.zip
RUN unzip /tmp/challenge-files.zip -d /app \
    && rm /tmp/challenge-files.zip \
    && pip install --no-cache-dir -r requirements.txt 'gunicorn==23.0.0'

COPY rsctf-start.sh /usr/local/bin/rsctf-start.sh

EXPOSE 1337
CMD ["bash", "/usr/local/bin/rsctf-start.sh"]
