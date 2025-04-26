# syntax=docker/dockerfile:1
FROM --platform=$BUILDPLATFORM docker.io/library/debian:bookworm-slim AS keyring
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

FROM --platform=$TARGETPLATFORM docker.io/library/debian:bookworm-slim AS runtime
ARG TARGETARCH
ARG USER_NAME=pp2host

USER root

COPY --from=keyring /etc/apt/keyrings /etc/apt/keyrings
RUN case "$TARGETARCH" in \
  "amd64")  PP2HOST_ARCH=amd64 PP2HOST_DEB_REV=-1+deb11 ;; \
  "arm64")  PP2HOST_ARCH=armhf PP2HOST_DEB_REV=-1+deb10 ;; \
  *)        echo "Unsupported architecture: $TARGETARCH" >&2 && return 1 ;; \
  esac \
  && echo "deb [signed-by=/etc/apt/keyrings/procyon-archive-keyring.gpg arch=$PP2HOST_ARCH] \
  http://procyon.ddns.net:8080/repos/apt/debian bookworm main" > /etc/apt/sources.list.d/procyon.list \
  && if [ "$PP2HOST_ARCH" = "armhf" ]; then dpkg --add-architecture "$PP2HOST_ARCH"; fi \
  && apt-get update \
  && DEBIAN_FRONTEND=noninteractive apt-get --yes --no-install-recommends install \
  curl \
  locales \
  pp2host=2.0.5"$PP2HOST_DEB_REV" \
  pwgen \
  rust-coreutils:"$PP2HOST_ARCH" \
  && rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/* \
  && localedef --inputfile=en_US --force --charmap=UTF-8 --alias-file=/usr/share/locale/locale.alias en_US.UTF-8 \
  && groupadd --system "$USER_NAME" \
  && useradd --gid "$USER_NAME" --system --no-create-home "$USER_NAME" \
  && mkdir --parents /var/run/pp2host \
  && chown --recursive "$USER_NAME":"$USER_NAME" /var/run/pp2host /etc/pp2host

ENV LANG=en_US.utf8
COPY ./docker-entrypoint.sh ./docker-healthcheck.sh /usr/local/bin/
EXPOSE 4500/tcp

USER $USER_NAME

WORKDIR /etc/pp2host
ENTRYPOINT ["docker-entrypoint.sh"]
HEALTHCHECK CMD ["docker-healthcheck.sh"]
