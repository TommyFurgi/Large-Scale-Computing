#!/bin/bash -l
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --time=00:05:00
#SBATCH --partition=plgrid-now
#SBATCH --account=plglscclass26-cpu
#SBATCH --output=hello.out

echo "Hello World from SLURM"
echo "Job ID: $SLURM_JOB_ID"
echo "Running on node: $SLURM_NODELIST"

echo "CPU information:"
lscpu

echo "Number of cores available for this job:"
echo $SLURM_CPUS_ON_NODE