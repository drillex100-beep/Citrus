FROM alpine:3.25@sha256:69447917796609cfd4bc55d0e4989e311549510ca3c5ee4eb768e25dce5f78bc AS builder
ARG TARGETPLATFORM
RUN echo "I'm building for $TARGETPLATFORM"

RUN apk add --no-cache gzip && \
    mkdir /citrus-config && \
    wget -O /citrus-config/geoip.metadb https://github.com/MetaCubeX/meta-rules-dat/releases/download/latest/geoip.metadb && \
    wget -O /citrus-config/geosite.dat https://github.com/MetaCubeX/meta-rules-dat/releases/download/latest/geosite.dat && \
    wget -O /citrus-config/geoip.dat https://github.com/MetaCubeX/meta-rules-dat/releases/download/latest/geoip.dat

COPY docker/file-name.sh /citrus/file-name.sh
WORKDIR /citrus
COPY bin/ bin/
RUN FILE_NAME="$(sh file-name.sh).gz" && \
    gzip -dc "bin/$FILE_NAME" > citrus && chmod +x citrus
FROM alpine:3.25@sha256:69447917796609cfd4bc55d0e4989e311549510ca3c5ee4eb768e25dce5f78bc
LABEL org.opencontainers.image.source="https://github.com/getmikan/Citrus"

RUN apk add --no-cache ca-certificates tzdata iptables

VOLUME ["/root/.config/citrus/"]

COPY --from=builder /citrus-config/ /root/.config/citrus/
COPY --from=builder /citrus/citrus /citrus
ENTRYPOINT [ "/citrus" ]
