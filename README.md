# Large Scale Computing

Laboratory assignments from the **Large Scale Computing** course at AGH University of Science and Technology (2025/2026).

**Author:** Tomasz Furgała

## Labs

| Lab | Topic | Directory |
|-----|-------|-----------|
| 2 | SLURM introduction — CPU vs GPU, data analysis on HPC | [`lab2-slurm-intro/`](lab2-slurm-intro/) |
| 3 | SLURM batch jobs — array jobs, Blender animation rendering | [`lab3-slurm-part2/`](lab3-slurm-part2/) |
| 4 | AWS cloud — serverless vs containers (Lambda, Fargate, EC2) | [`lab4-aws-cloud/`](lab4-aws-cloud/) |
| 5 | CAP theorem — consistency, availability, partition tolerance with Hazelcast | [`lab5-cap-theorem/`](lab5-cap-theorem/) |
| 6 | Kubernetes — NFS shared storage with Minikube | [`lab6-kubernetes/`](lab6-kubernetes/) |

Each directory contains a `README.md` with lab-specific instructions, results, and reports.

## Repository structure

```
.
├── lab2-slurm-intro/      # Jupyter notebooks, SLURM exercises
├── lab3-slurm-part2/      # Batch scripts, Blender rendering assignment
├── lab4-aws-cloud/        # AWS deployment scripts, load tests, results
├── lab5-cap-theorem/      # Hazelcast CAP demo (Maven project)
└── lab6-kubernetes/       # K8s manifests, NFS storage lab
```
