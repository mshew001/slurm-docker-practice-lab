# Basic Slurm practice lab image (Debian 13 ships Slurm 24.11 from the official archive)
FROM debian:trixie

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      slurm-wlm slurm-client slurmctld slurmd munge procps less \
 && rm -rf /var/lib/apt/lists/*

# Fixed UIDs so every node agrees on the user <-> UID mapping
RUN useradd --uid 2001 --create-home --shell /bin/bash alice \
 && useradd --uid 2002 --create-home --shell /bin/bash bob

COPY scripts/entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod 0755 /usr/local/bin/entrypoint.sh

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
