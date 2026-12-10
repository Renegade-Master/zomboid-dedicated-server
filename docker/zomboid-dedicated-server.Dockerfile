#   Project Zomboid Dedicated Server using SteamCMD Docker Image.
#   Copyright (C) 2021-2022 Renegade-Master [renegade.master.dev@protonmail.com]
#
#   This program is free software: you can redistribute it and/or modify
#   it under the terms of the GNU General Public License as published by
#   the Free Software Foundation, either version 3 of the License, or
#   (at your option) any later version.
#
#   This program is distributed in the hope that it will be useful,
#   but WITHOUT ANY WARRANTY; without even the implied warranty of
#   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
#   GNU General Public License for more details.
#
#   You should have received a copy of the GNU General Public License
#   along with this program.  If not, see <https://www.gnu.org/licenses/>.

#######################################################################
#   Author: Renegade-Master
#   Description: Base image for running a Dedicated Project Zomboid
#       server.
#   License: GNU General Public License v3.0 (see LICENSE)
#######################################################################

# Base Image
ARG BASE_IMAGE="docker.io/cm2network/steamcmd:latest"

FROM ${BASE_IMAGE}

ARG RCON_CLI_VERSION="0.10.3"
ARG RCON_CLI_SHA256="6962a641ebf9a5957bd0cda1b8acf3e34a23686ae709f6c6a14ac3898521a5cc"

ENV HOME="/home/steam"
ENV PATH="${STEAMCMDDIR}:/home/steam:$PATH"

# Add metadata labels
LABEL com.renegademaster.zomboid-dedicated-server.authors="Renegade-Master" \
    com.renegademaster.zomboid-dedicated-server.contributors="JohnEarle, ramielrowe" \
    com.renegademaster.zomboid-dedicated-server.source-repository="https://github.com/Renegade-Master/zomboid-dedicated-server" \
    com.renegademaster.zomboid-dedicated-server.image-repository="https://hub.docker.com/renegademaster/zomboid-dedicated-server"

# Copy the source files
COPY --chown=steam:steam src /home/steam/

# Install Python and prepare Steam's writable runtime directories
USER root
RUN apt-get update && apt-get upgrade -y \
    && apt-get install -y --no-install-recommends \
        curl python3-minimal iputils-ping procps tzdata \
    && curl --fail --location --silent --show-error \
        "https://github.com/gorcon/rcon-cli/releases/download/v${RCON_CLI_VERSION}/rcon-${RCON_CLI_VERSION}-amd64_linux.tar.gz" \
        --output /tmp/rcon-cli.tar.gz \
    && echo "${RCON_CLI_SHA256}  /tmp/rcon-cli.tar.gz" | sha256sum --check \
    && tar -xzf /tmp/rcon-cli.tar.gz -C /tmp \
    && install -o root -g root -m 0755 \
        "/tmp/rcon-${RCON_CLI_VERSION}-amd64_linux/rcon" /usr/local/bin/rcon \
    && rm -rf /tmp/rcon-cli.tar.gz "/tmp/rcon-${RCON_CLI_VERSION}-amd64_linux" \
    && mkdir -p /home/steam/Zomboid /home/steam/ZomboidDedicatedServer \
    && chown -R steam:steam /home/steam

USER steam
RUN steamcmd.sh +quit || { status=$?; cat /home/steam/Steam/logs/* || true; exit "$status"; }

# Run the setup script
ENTRYPOINT ["/bin/bash", "/home/steam/run_server.sh"]
