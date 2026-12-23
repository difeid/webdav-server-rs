FROM rust:1.100.1-slim-trixie AS build

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    libpam0g-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /usr/src/webdavd
COPY ./ ./

RUN cargo build --locked --release

FROM debian:trixie-slim
RUN apt-get update && apt-get upgrade -y && apt-get install -y --no-install-recommends \
    libpam0g \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

COPY --from=build /usr/src/webdavd/target/release/webdavd /usr/local/bin/
# Keep the old binary name for containers that override the command.
RUN ln -s webdavd /usr/local/bin/webdav-server
# Keep the old config path, so that existing /config mounts keep working.
COPY webdavd.toml /config/webdav-server.toml
# The default data directory of webdavd.toml, usually a mounted volume.
RUN mkdir -p /var/www/html

ARG VERSION=dev
LABEL org.opencontainers.image.url="https://github.com/difeid/webdav-server-rs" \
      org.opencontainers.image.source="https://github.com/difeid/webdav-server-rs" \
      org.opencontainers.image.title="WebDAV server" \
      org.opencontainers.image.description="webdavd (https://github.com/ArcticLampyrid/webdavd-rs) packaged as a Docker image" \
      org.opencontainers.image.version="${VERSION}" \
      org.opencontainers.image.licenses="Apache-2.0"

EXPOSE 4918
CMD ["webdavd", "-c", "/config/webdav-server.toml"]
