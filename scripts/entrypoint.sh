#!/bin/bash
# Start munged and then slurmctld or slurmd, depending on SLURM_LAB_ROLE.
set -euo pipefail
ROLE="${SLURM_LAB_ROLE:-slurmd}"
log() { echo "[entrypoint:${ROLE}:$(hostname)] $*"; }

mkdir -p /etc/slurm /run/munge /var/spool/slurmctld /var/spool/slurmd /var/log/slurm
cp /opt/slurm-lab/config/slurm.conf /opt/slurm-lab/config/cgroup.conf /etc/slurm/
chown -R slurm:slurm /etc/slurm /var/spool/slurmctld /var/spool/slurmd /var/log/slurm
chown munge:munge /run/munge

# One shared Munge key for all containers, created by whichever starts first
if [ ! -s /munge-key/munge.key ]; then
  if mkdir /munge-key/.lock 2>/dev/null; then
    dd if=/dev/urandom bs=1 count=1024 2>/dev/null > /munge-key/.munge.key.tmp
    mv /munge-key/.munge.key.tmp /munge-key/munge.key
    rmdir /munge-key/.lock
  else
    for _ in $(seq 1 60); do [ -s /munge-key/munge.key ] && break; sleep 1; done
  fi
fi
cp /munge-key/munge.key /etc/munge/munge.key
chown munge:munge /etc/munge/munge.key
chmod 0400 /etc/munge/munge.key

su -s /bin/bash munge -c "/usr/sbin/munged"
for _ in $(seq 1 20); do munge -n 2>/dev/null | unmunge >/dev/null 2>&1 && break; sleep 0.5; done
log "munged started"

case "$ROLE" in
  slurmctld)
    log "starting slurmctld"
    exec slurmctld -D
    ;;
  slurmd)
    for _ in $(seq 1 60); do [[ "$(scontrol ping 2>/dev/null)" == *UP* ]] && break; sleep 2; done
    log "starting slurmd"
    exec slurmd -D "$@"
    ;;
  *)
    log "unknown role '$ROLE'"; exit 1 ;;
esac
