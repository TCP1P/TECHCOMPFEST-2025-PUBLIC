FROM ubuntu:latest

RUN apt-get -y update
RUN apt-get -y install libc6 libstdc++6 gosu && rm -rf /var/lib/apt/lists/*

RUN useradd -ms /bin/bash ctf
RUN echo "ctf:ctf" | chpasswd

COPY src /src
COPY start.sh /usr/local/bin/start-challenge

RUN chown -R ctf:ctf /src
RUN chmod -R 744 /src

WORKDIR /src

RUN chmod +x main
RUN chmod 0555 /usr/local/bin/start-challenge

EXPOSE 8000
CMD ["/usr/local/bin/start-challenge"]
