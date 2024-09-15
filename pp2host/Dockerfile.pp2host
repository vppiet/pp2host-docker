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
ARG USER_NAME=pp2host

COPY --from=keyring /etc/apt/keyrings /etc/apt/keyrings
RUN echo "deb [signed-by=/etc/apt/keyrings/procyon-archive-keyring.gpg arch=armhf] http://procyon.ddns.net:8080/repos/apt/debian buster main" > /etc/apt/sources.list.d/procyon.list \
  && dpkg --add-architecture armhf \
  && apt-get update \
  && DEBIAN_FRONTEND=noninteractive apt-get --yes --no-install-recommends install \
  pp2host \
  && rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/* \
  && sed -i "s/^DAEMON_USER=.*/DAEMON_USER=$USER_NAME/" /etc/pp2host/pp2host.conf \
  && groupadd --system "$USER_NAME" \
  && useradd --gid "$USER_NAME" --system "$USER_NAME" \
  && mkdir -p /var/run/pp2host \
  && chown --recursive "$USER_NAME":"$USER_NAME" /var/run/pp2host /etc/pp2host

COPY ./pp2host-start.sh /usr/local/bin/pp2host-start

EXPOSE 4500/tcp

USER $USER_NAME

WORKDIR /etc/pp2host
CMD ["/usr/local/bin/pp2host-start"]
