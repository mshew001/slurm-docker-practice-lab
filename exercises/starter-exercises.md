# Starter Exercises

Open a shell on the controller: `docker compose exec slurmctld bash`.

## 1. Inspect the cluster

Show every node with its state and CPU count, and find which partition is the default.

**Answer**

```bash
sinfo -N -l
sinfo
```

The default partition is marked with `*` (here `debug*`). All three nodes should be `idle`.

## 2. Submit a batch job and read its output

As `alice`, submit a batch job that prints the node name and sleeps 5 seconds, writing output to `/tmp/job-%j.out`. Watch it in the queue.

**Answer**

```bash
su -s /bin/bash alice
sbatch -o /tmp/job-%j.out --wrap='hostname; sleep 5'
squeue
cat /tmp/job-*.out
```

Note: output files are written on the compute node that ran the job, so use `docker compose exec compute1 cat /tmp/job-<id>.out` from your laptop if the file is not visible on the controller.

## 3. Drain and resume a node

As root, drain `compute2` with a reason, confirm the state, then resume it.

**Answer**

```bash
scontrol update nodename=compute2 state=drain reason='testing drain'
sinfo -N -n compute2
sinfo -R
scontrol update nodename=compute2 state=resume
sinfo -N -n compute2
```

Draining prevents new jobs from starting on the node. `sinfo -R` shows the reason, time and the user who set it.
