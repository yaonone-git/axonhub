FROM ghcr.io/fatedier/frpc:v0.72.1 AS frp

FROM looplj/axonhub:v1.0.0-rc.6

USER root

RUN set -eux; \
    apk update; \
    apk upgrade zlib; \
    apk add --no-cache \
        tini \
        bash \
        ca-certificates; \
    rm -rf /var/cache/apk/*

# 复制 frpc 客户端
COPY --from=frp /usr/bin/frpc /usr/local/bin/frpc

COPY frpc.toml /etc/frp/frpc.toml
COPY server.crt /etc/frp/server.crt
COPY start.sh /usr/local/bin/start.sh

RUN set -eux; \
    chmod 0755 /usr/local/bin/frpc /usr/local/bin/start.sh; \
    chmod 0644 /etc/frp/frpc.toml /etc/frp/server.crt; \
    mkdir -p /data; \
    chown 10014:10014 /data

# 明确应用监听地址与端口
ENV AXONHUB_SERVER_HOST=0.0.0.0 \
    AXONHUB_SERVER_PORT=8090 \
    HOME=/data

WORKDIR /app

USER 10014:10014

EXPOSE 8090

ENTRYPOINT ["/sbin/tini", "--", "/usr/local/bin/start.sh"]
CMD ["/app/axonhub"]
