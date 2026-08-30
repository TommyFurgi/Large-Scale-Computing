#!/bin/bash -l
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4
#SBATCH --mem-per-cpu=1G
#SBATCH --time=02:00:00
#SBATCH --partition=plgrid
#SBATCH --account=plglscclass26-cpu
#SBATCH --array=1-100
#SBATCH --output=render_%A_%a.out

module load blender

SCENE=repeat_zone_flower_by_MiRA.blend

echo "Rendering frame $SLURM_ARRAY_TASK_ID"

blender -b $SCENE -o //render_ -x 1 -f $SLURM_ARRAY_TASK_ID