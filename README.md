# minicluster

A small HPC and Kubernetes lab cluster that runs on a single workstation, built for experimentation and study.

The project covers the full lifecycle of a compute cluster, from a bare node PXE booting to a batch job or an inference request running on it.
KVM virtual machines stand in for physical hardware, so the full stack can be exercised without access to a real cluster.
The entire cluster is meant to be rebuildable with a single command.

Infrastructure is provisioned with OpenTofu (Terraform-compatible) and configured with Ansible.
Documentation is written for an operator debugging the cluster at 3am.

## Requirements

### Host

- 32 GB RAM or more
- KVM virtualization stack (libvirt + QEMU), with the operating user in the `libvirt` group
- Optional: a local GPU or a rented GPU instance

### Tooling

```
opentofu>=1.13.11
ansible>=14.3.1
kubectl>=1.37.0
kubernetes-helm>=4.3.2
```

The setup is working when a throwaway VM can be created with `tofu apply` and removed with `tofu destroy`.

## Layout

The resource budget is one head node and 3-4 workers at 2 vCPU / 4 GB each.

```
tofu/        VMs, networks, storage pools (libvirt provider)
ansible/     roles for the head node, Slurm, Kubernetes, monitoring
docs/        architecture, decisions, runbooks, postmortems
bench/       benchmark scripts and raw results
```

## Roadmap

### Phase 1: bare-metal style provisioning

- [ ] Two networks: management (PXE, SSH) and data (cluster traffic)
- [ ] Head node with DHCP/TFTP and Warewulf
- [ ] Diskless worker VMs that PXE boot from the head node
- [ ] Ansible configures the head node, and Warewulf manages the worker images
- [ ] `make up` / `make down` rebuild everything from scratch
- [ ] Documentation covering how provisioning works, how to add a node, and common failure modes with their symptoms

### Phase 2: HPC

- [ ] Slurm (slurmctld on the head node, slurmd on the workers, munge for authentication)
- [ ] Shared storage, starting with NFS and moving to BeeGFS
- [ ] OpenMPI, OSU micro-benchmarks and a small HPL run
- [ ] Analysis of the factors limiting performance (virtio networking, memory bandwidth, oversubscription)
- [ ] Monitoring with Prometheus, Grafana, node_exporter and a Slurm exporter

### Phase 3: Kubernetes platform

- [ ] kubeadm cluster with Cilium as CNI (kubeadm rather than k3s, to keep the control plane visible)
- [ ] GitOps with Argo CD or Flux, with the cluster state tracked in this repository
- [ ] LLM inference service using llama.cpp server or vLLM on CPU with a small model
- [ ] Service SLOs, alerting, horizontal autoscaling and load testing with k6
- [ ] Failure drills (node loss, full disk, broken DNS, expired certificate), each followed by a postmortem

### Phase 4: GPU workloads

- [ ] The same OpenTofu modules, targeting a rented single-GPU cloud instance
- [ ] NVIDIA driver, GPU Operator and DCGM exporter
- [ ] vLLM throughput and latency measured against batch size and quantization
- [ ] Same-day teardown, with the incurred cost recorded

### Future work

- [ ] Spine-leaf network in containerlab with FRR, running BGP and then EVPN-VXLAN, with the cluster attached
- [ ] Slurm on Kubernetes (Slinky), compared against the phase 2 setup
- [ ] Lustre as an alternative to BeeGFS

## Non-goals

- Production hardening.
  This is a lab environment. Secrets are lab secrets and nothing is exposed to the internet.
- Accurate performance characterization.
  Benchmark results reflect the host hardware only and do not generalize.
