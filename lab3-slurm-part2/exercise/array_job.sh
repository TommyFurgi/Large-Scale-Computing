#!/bin/bash -l
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --time=00:02:00
#SBATCH --partition=plgrid
#SBATCH --account=plglscclass26-cpu
#SBATCH --array=1-5
#SBATCH --output=output_%A_%a.txt

FILE=input.txt

echo "Task ID: $SLURM_ARRAY_TASK_ID"

sed -n "${SLURM_ARRAY_TASK_ID}p" $FILE