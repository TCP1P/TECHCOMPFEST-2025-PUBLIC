FROM ubuntu:22.04
ENV DEBIAN_FRONTEND=noninteractive

RUN apt update && apt install -y xinetd libpixman-1-dev libepoxy-dev libspice-server-dev libfdt-dev libusb-1.0-0-dev libasound-dev libaio-dev libslirp-dev
RUN groupadd -r ctf && useradd -r -g ctf ctf

WORKDIR /home/ctf

COPY chall/bzImage .
COPY chall/rootfs.cpio.gz .
COPY chall/run.sh .
COPY chall/bios .
# Oversized COPY input is fetched immutably when this image is built.
ADD --checksum=sha256:fd3d6acdaa81b0e82346b18acf3db1c683ce717d300265a7cbe669bcd022688b https://raw.githubusercontent.com/TCP1P/TECHCOMPFEST-2025-PUBLIC/abaab5c5e1f657e6827155fc9d4f46abe871f6a7/quals/Pwn/ezpu/chall/qemu-system-x86_64 .

RUN echo '#!/bin/bash\nservice xinetd restart && /bin/sleep infinity' > /etc/init.sh
RUN echo 'service ctf\n\
{\n\
    disable = no\n\
    socket_type = stream\n\
    protocol = tcp\n\
    wait = no\n\
    user = ctf\n\
    type = UNLISTED\n\
    port = 10001\n\
    bind = 0.0.0.0\n\
    server = /home/ctf/run.sh\n\
}' > /etc/xinetd.d/ctf

RUN chmod 400 /etc/xinetd.d/ctf
RUN chmod 444 /home/ctf/*
RUN chmod 550 /home/ctf/run.sh /etc/init.sh /home/ctf/qemu-system-x86_64
RUN chmod 1733 /tmp /var/tmp /dev/shm
RUN chown -R root:ctf /home/ctf

RUN service xinetd restart
RUN apt-get update && apt-get install -y --no-install-recommends python3 gzip \
    && rm -rf /var/lib/apt/lists/*

# RSCTF dynamic-flag compatibility layer. The build-time scan records
# exact marker-bearing files; runtime replacement is therefore bounded
# to those files instead of walking the image on every team start.
USER root
COPY rsctf-entrypoint.sh /usr/local/bin/rsctf-entrypoint
COPY rsctf-prepare-flag.sh /usr/local/bin/rsctf-prepare-flag
RUN set -eu; \
    chmod 0555 /usr/local/bin/rsctf-entrypoint; \
    : > /etc/rsctf-flag-targets; \
    for root in /home/ctf /app /src /srv /home /opt /var/www /challenge /chall /ctf /root /usr/src /usr/local/bin /workspace /flag /flag.txt; do \
      if [ -e "$root" ]; then \
        find "$root" -xdev -type f ! -path /usr/local/bin/rsctf-entrypoint -exec grep -lF -e RSCTF_DYNAMIC_FLAG_32d043d7433e7752506b51761ce5fddd6bcecf -e RSCTF_DYNAMIC_FLAG_65c1be0ad26e999ec68205dbef3223676 {} + >> /etc/rsctf-flag-targets 2>/dev/null || true; \
      fi; \
    done; \
    sort -u /etc/rsctf-flag-targets > /etc/rsctf-flag-targets.sorted; \
    mv /etc/rsctf-flag-targets.sorted /etc/rsctf-flag-targets; \
    while IFS= read -r target; do [ -f "$target" ] && chmod a+w "$target"; done < /etc/rsctf-flag-targets; \
    chmod 0555 /usr/local/bin/rsctf-prepare-flag
ENTRYPOINT ["/usr/local/bin/rsctf-entrypoint"]
