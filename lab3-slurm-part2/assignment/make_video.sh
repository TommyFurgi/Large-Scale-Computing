#!/bin/bash -l
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --time=00:05:00
#SBATCH --partition=plgrid
#SBATCH --account=plglscclass26-cpu
#SBATCH --output=video.out

module load ffmpeg

ffmpeg -framerate 24 -i animation/render_%04d.png animation.mp4