FROM library/debian:bookworm-slim AS keyring
USER root

WORKDIR /tmp/pp2host
ADD http://procyon.ddns.net:8080/propilkki_pub.gpg.key .
RUN apt-get update \
  && apt-get --yes --no-install-recommends install \
  gpg \
  gpg-agent \
  && rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/* \
  && gpg --no-default-keyring --keyring ./procyon_temp.gpg \
  --import propilkki_pub.gpg.key \
  && gpg --no-default-keyring --keyring ./procyon_temp.gpg \
  --export --output /etc/apt/keyrings/procyon-archive-keyring.gpg

FROM library/debian:bookworm-slim AS final
USER root
ARG TARGETARCH
ARG USER_NAME=pp2host

COPY --from=keyring /etc/apt/keyrings /etc/apt/keyrings
RUN case "$TARGETARCH" in \
  "amd64")  PP2HOST_ARCH=amd64 ;; \
  "arm64")  PP2HOST_ARCH=armhf ;; \
  *)        echo "Unsupported architecture: $TARGETARCH" >&2 && return 1 ;; \
  esac \
  && echo "deb [signed-by=/etc/apt/keyrings/procyon-archive-keyring.gpg arch=$PP2HOST_ARCH] \
  http://procyon.ddns.net:8080/repos/apt/debian buster main" > /etc/apt/sources.list.d/procyon.list \
  && if [ "$PP2HOST_ARCH" = "armhf" ]; then dpkg --add-architecture "$PP2HOST_ARCH"; fi \
  && apt-get update \
  && DEBIAN_FRONTEND=noninteractive apt-get --yes --no-install-recommends install \
  pp2host \
  && rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/* \
  && groupadd --system "$USER_NAME" \
  && useradd --gid "$USER_NAME" --system --no-create-home "$USER_NAME" \
  && mkdir -p /var/run/pp2host \
  && chown --recursive "$USER_NAME":"$USER_NAME" /var/run/pp2host /etc/pp2host

USER $USER_NAME

WORKDIR /etc/pp2host
ENTRYPOINT [ \
  "stdbuf", "--output=L", \
  "/usr/sbin/pp2host", \
  "-start", \
  "-pid", "/var/run/pp2host/pp2host.pid", \
  "-pathdata", "/usr/share/pp2host", \
  "-pathsettings", "/etc/pp2host/pp2host.conf", \
  "-pathlogs", "/etc/pp2host/static", \
  "-pathtemp", "/etc/pp2host/static" \
  ]
