FROM debian:trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends curl ca-certificates tini && rm -rf /var/lib/apt/lists/*
ENV LANG=C.UTF-8
WORKDIR /app
COPY setup.sh rproj.toml rproj.lock ./
RUN bash setup.sh && chmod 755 /root
COPY . .
ENTRYPOINT ["tini", "--"]
CMD ["rig", "run", "make"]
