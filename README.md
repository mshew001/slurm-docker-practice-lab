# slurm-docker-practice-lab

A small, free **3-node Slurm cluster** that runs on your laptop with Docker Compose. I put it together for people who want to learn `sinfo`, `srun`, `sbatch`, `squeue` and basic node administration but don't have a real HPC cluster to practice on.

![Slurm Practice Lab terminal demo](assets/demo.gif)

```
                 docker compose (private network)
        ┌────────────────────────────────────────────┐
        │                                            │
        │              ┌───────────┐                 │
        │              │ slurmctld │  <- shell here  │
        │              │controller │                 │
        │              └─────┬─────┘                 │
        │         ┌──────────┼──────────┐            │
        │    ┌────┴────┐ ┌───┴─────┐ ┌───┴─────┐     │
        │    │compute1 │ │compute2 │ │compute3 │     │
        │    │ 2 CPUs  │ │ 2 CPUs  │ │ 2 CPUs  │     │
        │    └─────────┘ └─────────┘ └─────────┘     │
        │                                            │
        │    shared Munge key (generated on start)   │
        └────────────────────────────────────────────┘
```

## Quickstart

```bash
git clone https://github.com/mshew001/slurm-docker-practice-lab.git
cd slurm-docker-practice-lab
docker compose up -d --build
docker compose exec slurmctld bash
```

Then, inside the container:

```bash
sinfo -N -l
srun hostname
su -s /bin/bash alice
sbatch --wrap='hostname; sleep 5'
squeue
```

Stop: `docker compose down`.

## What's included

- `docker-compose.yml`: controller + 3 compute nodes
- `Dockerfile`: Debian 13 with Slurm 24.11 packages from the official Debian archive, plus lab users `alice` and `bob`
- `config/slurm.conf`, `config/cgroup.conf`: commented basic configuration
- `scripts/entrypoint.sh`: starts Munge and the right daemon for each container
- `exercises/starter-exercises.md`: 3 starter exercises with answers

Requirements: Docker Engine with the Compose plugin. No GPU required.

## Notes

- Unprivileged containers cannot manage cgroup v2, so the lab uses `proctrack/linuxproc` and `CgroupPlugin=disabled` (Slurm 24.11+). On real clusters use cgroup-based tracking and enforcement.
- There is no accounting database in this free version, so `sacct` is not available.

## Starter exercises

See [`exercises/starter-exercises.md`](exercises/starter-exercises.md).

## Going further

If you want more than the basics, the full **Slurm Practice Lab + New HPC Admin Kit** adds:

- Slurm accounting with slurmdbd + MariaDB: accounts, users, QoS limits and fairshare
- A GPU node with **mock GPUs** for practicing `--gres=gpu:1` and `--gpus=2` without a GPU
- Production-style Ansible playbooks for Ubuntu/Debian and RHEL-family hosts
- Day-1 to Day-30 new-admin checklists, a troubleshooting runbook and a command cheat sheet (PDF + Markdown)
- 20 lab exercises with worked solutions

→ [Slurm Practice Lab + New HPC Admin Kit](https://mshew001.gumroad.com/l/jlxkrp)

## License

MIT. See [LICENSE](LICENSE). Slurm is developed by SchedMD LLC; this project is independent and not affiliated with SchedMD.

## More Free HPC & AI Infra Starters

Other free HPC and AI infra starters from me on GitHub:
- [hpc-ai-infra-interview-prep](https://github.com/mshew001/hpc-ai-infra-interview-prep): 25 HPC, Slurm and GPU interview questions with full answers
- [gpu-cluster-health-check](https://github.com/mshew001/gpu-cluster-health-check): GPU node quick check, top-10 Xid cheat sheet and starter Prometheus alerts
- [private-ai-server-starter](https://github.com/mshew001/private-ai-server-starter): self-hosted Ollama + Open WebUI starter, GPU preflight script and VRAM cheat sheet
All four full kits are in the [Complete HPC, GPU & Private AI Infrastructure Bundle](https://mshew001.gumroad.com/l/vilpea) for $89 ($136 if bought separately).

Want all four starters in one place offline? The free [HPC, GPU & AI Infra Quick-Reference Starter Pack ($0)](https://mshew001.gumroad.com/l/hpc-gpu-starter-pack) bundles the reference sheets from all four repos into a 17-page PDF handbook, along with the scripts.
