FROM looplj/axonhub:v1.0.0-rc.6

USER root

RUN apk update && \
    apk upgrade zlib && \
    apk add --no-cache tini && \
    rm -rf /var/cache/apk/*

USER 10014
