# Lab 3 – Batch Jobs with SLURM

## Exercises

### Exercise 1 – Hello World Batch Job
A simple SLURM batch script was created to test job submission. The script retrieves CPU details and environment variables to report available resources.

**Batch Script (`hello_world.sh`):**
```bash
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
```

**Subbmision:**
```
sbatch hello_world.sh
```

### Exercise 2 – Array Job
An array job was implemented where each task processes a specific line from a text file based on its `SLURM_ARRAY_TASK_ID`.

**Array Script (`array_job.sh`):**
```bash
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
```

As a result obtained 5 output files and every contains printed another line of `output.txt` file.

## Assignment: Animation Rendering with Blender
This assignment demonstrates how to render frames of a Blender animation using SLURM array jobs, allowing multiple frames to be processed in parallel on a compute cluster.

**Demo Scene**
- Scene: Repeat Zone – Flower (from Blender demo files)
- Frames rendered: 1–100

**Job Configuration**
The SLURM job was configured according to the assignment recommendations:
- Nodes: 1
- Tasks per node: 1
- CPUs per task: 4
- Memory per CPU: 1 GB
- Partition: plgrid

Array jobs were used so that each task rendered a single frame.

**Rendering Script**
The script `blend.sh` used to render frames is as follows:
```bash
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
```

This created 100 tasks, each rendering a single frame in parallel.

### Creating the Final Animation

After all frames were rendered, they were combined into a video using ffmpeg:
```bash
module load ffmpeg
ffmpeg -framerate 24 -i animation/render_%04d.png animation.mp4
```
This produced the final animation file `animation.mp4`.

### Information about jobs

To obtain information about jobs used following command:
```bash
hpc-jobs-history --user $USER
```

As a result:
```bash 
ID                         Name         Partition   Nodes   Cores   GPUs   Decl._mem   Mem._%_usage    Eff.   CPU._used   GPUtime_[h]   Wall._Used   Wall._Req.              End_Time 
--                         ----         ---------   -----   -----   ----   ---------   ------------    ----   ---------   -----------   ----------   ----------              --------
19594817_2             blend.sh            plgrid       1       4      0      4.0GiB           5.5%   95.8%    00:06:48            --     00:01:42     02:00:00   2026-03-11 12:41:45 
19594817_1             blend.sh            plgrid       1       4      0      4.0GiB           5.5%   96.4%    00:07:00            --     00:01:45     02:00:00   2026-03-11 12:41:48 
19594817_4             blend.sh            plgrid       1       4      0      4.0GiB           5.5%   95.9%    00:07:00            --     00:01:45     02:00:00   2026-03-11 12:41:48 
19594817_8             blend.sh            plgrid       1       4      0      4.0GiB           5.6%   94.9%    00:07:04            --     00:01:46     02:00:00   2026-03-11 12:41:49 
19594817_5             blend.sh            plgrid       1       4      0      4.0GiB           5.6%   95.7%    00:07:08            --     00:01:47     02:00:00   2026-03-11 12:41:50 
19594817_6             blend.sh            plgrid       1       4      0      4.0GiB           5.6%   95.0%    00:07:12            --     00:01:48     02:00:00   2026-03-11 12:41:51 
19594817_12            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   95.7%    00:07:12            --     00:01:48     02:00:00   2026-03-11 12:41:51 
19594817_3             blend.sh            plgrid       1       4      0      4.0GiB           5.5%   96.0%    00:07:16            --     00:01:49     02:00:00   2026-03-11 12:41:52 
19594817_10            blend.sh            plgrid       1       4      0      4.0GiB           5.6%   94.9%    00:07:20            --     00:01:50     02:00:00   2026-03-11 12:41:53 
19594817_11            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   95.4%    00:07:24            --     00:01:51     02:00:00   2026-03-11 12:41:54 
19594817_9             blend.sh            plgrid       1       4      0      4.0GiB           5.6%   95.5%    00:07:28            --     00:01:52     02:00:00   2026-03-11 12:41:55 
19594817_14            blend.sh            plgrid       1       4      0      4.0GiB           5.6%   95.8%    00:07:28            --     00:01:52     02:00:00   2026-03-11 12:41:55 
19594817_16            blend.sh            plgrid       1       4      0      4.0GiB           5.6%   95.5%    00:07:28            --     00:01:52     02:00:00   2026-03-11 12:41:55 
19594817_7             blend.sh            plgrid       1       4      0      4.0GiB           5.5%   97.7%    00:07:36            --     00:01:54     02:00:00   2026-03-11 12:41:57 
19594817_13            blend.sh            plgrid       1       4      0      4.0GiB           5.6%   95.6%    00:07:36            --     00:01:54     02:00:00   2026-03-11 12:41:57 
19594817_15            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   95.7%    00:07:56            --     00:01:59     02:00:00   2026-03-11 12:42:02 
19594817_17            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   96.0%    00:08:08            --     00:02:02     02:00:00   2026-03-11 12:42:05 
19594817_18            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   95.8%    00:08:16            --     00:02:04     02:00:00   2026-03-11 12:42:07 
19594817_19            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   96.2%    00:08:20            --     00:02:05     02:00:00   2026-03-11 12:42:08 
19594817_21            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   95.1%    00:08:36            --     00:02:09     02:00:00   2026-03-11 12:42:12 
19594817_20            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   95.8%    00:08:48            --     00:02:12     02:00:00   2026-03-11 12:42:15 
19594817_22            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   95.9%    00:09:36            --     00:02:24     02:00:00   2026-03-11 12:42:27 
19594817_23            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   96.3%    00:09:44            --     00:02:26     02:00:00   2026-03-11 12:42:29 
19594817_25            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   96.2%    00:10:20            --     00:02:35     02:00:00   2026-03-11 12:42:38 
19594817_24            blend.sh            plgrid       1       4      0      4.0GiB           5.6%   96.7%    00:10:40            --     00:02:40     02:00:00   2026-03-11 12:42:43 
19594817_26            blend.sh            plgrid       1       4      0      4.0GiB           5.7%   97.0%    00:11:40            --     00:02:55     02:00:00   2026-03-11 12:42:58 
19594817_27            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   97.1%    00:12:08            --     00:03:02     02:00:00   2026-03-11 12:43:05 
19594817_29            blend.sh            plgrid       1       4      0      4.0GiB           5.6%   97.1%    00:12:40            --     00:03:10     02:00:00   2026-03-11 12:43:13 
19594817_28            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   97.0%    00:12:56            --     00:03:14     02:00:00   2026-03-11 12:43:17 
19594817_30            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   97.2%    00:14:28            --     00:03:37     02:00:00   2026-03-11 12:43:40 
19594817_31            blend.sh            plgrid       1       4      0      4.0GiB           5.4%   97.6%    00:15:08            --     00:03:47     02:00:00   2026-03-11 12:43:50 
19594817_32            blend.sh            plgrid       1       4      0      4.0GiB          34.3%   97.4%    00:16:04            --     00:04:01     02:00:00   2026-03-11 12:44:04 
19594817_33            blend.sh            plgrid       1       4      0      4.0GiB           5.7%   97.5%    00:16:56            --     00:04:14     02:00:00   2026-03-11 12:44:17 
19594817_34            blend.sh            plgrid       1       4      0      4.0GiB           5.6%   97.7%    00:18:40            --     00:04:40     02:00:00   2026-03-11 12:44:43 
19594817_35            blend.sh            plgrid       1       4      0      4.0GiB           5.6%   97.8%    00:20:16            --     00:05:04     02:00:00   2026-03-11 12:45:07 
19594817_37            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   97.7%    00:20:40            --     00:05:10     02:00:00   2026-03-11 12:45:13 
19594817_36            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   98.0%    00:21:48            --     00:05:27     02:00:00   2026-03-11 12:45:30 
19594817_38            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   98.3%    00:24:44            --     00:06:11     02:00:00   2026-03-11 12:46:14 
19594817_39            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   98.2%    00:25:28            --     00:06:22     02:00:00   2026-03-11 12:46:25 
19594817_40            blend.sh            plgrid       1       4      0      4.0GiB           5.6%   98.3%    00:28:40            --     00:07:10     02:00:00   2026-03-11 12:47:13 
19594817_41            blend.sh            plgrid       1       4      0      4.0GiB          21.5%   98.6%    00:30:04            --     00:07:31     02:00:00   2026-03-11 12:47:34 
19594817_42            blend.sh            plgrid       1       4      0      4.0GiB           6.1%   98.6%    00:32:40            --     00:08:10     02:00:00   2026-03-11 12:48:13 
19594817_44            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   98.5%    00:34:16            --     00:08:34     02:00:00   2026-03-11 12:48:37 
19594817_43            blend.sh            plgrid       1       4      0      4.0GiB           5.6%   98.6%    00:35:04            --     00:08:46     02:00:00   2026-03-11 12:48:49 
19594817_45            blend.sh            plgrid       1       4      0      4.0GiB           5.6%   98.7%    00:39:32            --     00:09:53     02:00:00   2026-03-11 12:49:56 
19594817_48            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   98.7%    00:40:28            --     00:10:07     02:00:00   2026-03-11 12:50:10 
19594817_46            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   98.8%    00:42:12            --     00:10:33     02:00:00   2026-03-11 12:50:36 
19594817_47            blend.sh            plgrid       1       4      0      4.0GiB           5.6%   98.8%    00:43:36            --     00:10:54     02:00:00   2026-03-11 12:50:57 
19594817_49            blend.sh            plgrid       1       4      0      4.0GiB           5.6%   98.8%    00:46:48            --     00:11:42     02:00:00   2026-03-11 12:51:45 
19594817_55            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   99.0%    00:47:52            --     00:11:58     02:00:00   2026-03-11 12:52:01 
19594817_50            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   98.9%    00:48:00            --     00:12:00     02:00:00   2026-03-11 12:52:03 
19594817_51            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   98.9%    00:49:04            --     00:12:16     02:00:00   2026-03-11 12:52:19 
19594817_59            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   99.0%    00:49:12            --     00:12:18     02:00:00   2026-03-11 12:52:21 
19594817_63            blend.sh            plgrid       1       4      0      4.0GiB           5.6%   98.9%    00:49:52            --     00:12:28     02:00:00   2026-03-11 12:52:31 
19594817_91            blend.sh            plgrid       1       4      0      4.0GiB           5.6%   99.3%    00:50:36            --     00:12:39     02:00:00   2026-03-11 12:52:42 
19594817_94            blend.sh            plgrid       1       4      0      4.0GiB           5.6%   99.1%    00:50:48            --     00:12:42     02:00:00   2026-03-11 12:52:45 
19594817_82            blend.sh            plgrid       1       4      0      4.0GiB           5.4%   99.0%    00:51:00            --     00:12:45     02:00:00   2026-03-11 12:52:48 
19594817_97            blend.sh            plgrid       1       4      0      4.0GiB           5.8%   99.1%    00:51:04            --     00:12:46     02:00:00   2026-03-11 12:52:49 
19594817_71            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   98.9%    00:51:08            --     00:12:47     02:00:00   2026-03-11 12:52:50 
19594817_52            blend.sh            plgrid       1       4      0      4.0GiB           5.6%   99.1%    00:51:44            --     00:12:56     02:00:00   2026-03-11 12:52:59 
19594817_83            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   99.0%    00:51:48            --     00:12:57     02:00:00   2026-03-11 12:53:00 
19594817_53            blend.sh            plgrid       1       4      0      4.0GiB           5.6%   99.0%    00:52:16            --     00:13:04     02:00:00   2026-03-11 12:53:07 
19594817_93            blend.sh            plgrid       1       4      0      4.0GiB           5.6%   99.0%    00:52:32            --     00:13:08     02:00:00   2026-03-11 12:53:11 
19594817_57            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   98.9%    00:52:40            --     00:13:10     02:00:00   2026-03-11 12:53:13 
19594817_54            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   99.0%    00:53:20            --     00:13:20     02:00:00   2026-03-11 12:53:23 
19594817_61            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   99.0%    00:53:36            --     00:13:24     02:00:00   2026-03-11 12:53:27 
19594817_62            blend.sh            plgrid       1       4      0      4.0GiB           8.1%   99.0%    00:54:08            --     00:13:32     02:00:00   2026-03-11 12:53:35 
19594817_100           blend.sh            plgrid       1       4      0      4.0GiB           6.1%   99.2%    00:54:20            --     00:13:35     02:00:00   2026-03-11 12:53:38 
19594817_74            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   99.1%    00:54:24            --     00:13:36     02:00:00   2026-03-11 12:53:39 
19594817_86            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   99.0%    00:54:32            --     00:13:38     02:00:00   2026-03-11 12:53:41 
19594817_96            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   99.3%    00:54:48            --     00:13:42     02:00:00   2026-03-11 12:53:45 
19594817_56            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   99.0%    00:54:56            --     00:13:44     02:00:00   2026-03-11 12:53:47 
19594817_58            blend.sh            plgrid       1       4      0      4.0GiB           5.6%   99.1%    00:54:56            --     00:13:44     02:00:00   2026-03-11 12:53:47 
19594817_73            blend.sh            plgrid       1       4      0      4.0GiB           5.6%   99.0%    00:55:00            --     00:13:45     02:00:00   2026-03-11 12:53:48 
19594817_64            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   99.0%    00:55:24            --     00:13:51     02:00:00   2026-03-11 12:53:54 
19594817_60            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   99.0%    00:55:44            --     00:13:56     02:00:00   2026-03-11 12:53:59 
19594817_66            blend.sh            plgrid       1       4      0      4.0GiB           6.6%   99.1%    00:56:00            --     00:14:00     02:00:00   2026-03-11 12:54:03 
19594817_68            blend.sh            plgrid       1       4      0      4.0GiB           6.8%   99.1%    00:56:00            --     00:14:00     02:00:00   2026-03-11 12:54:03 
19594817_99            blend.sh            plgrid       1       4      0      4.0GiB          34.2%   99.2%    00:56:04            --     00:14:01     02:00:00   2026-03-11 12:54:04 
19594817_77            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   99.1%    00:56:16            --     00:14:04     02:00:00   2026-03-11 12:54:07 
19594817_89            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   99.3%    00:56:16            --     00:14:04     02:00:00   2026-03-11 12:54:07 
19594817_65            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   99.0%    00:56:24            --     00:14:06     02:00:00   2026-03-11 12:54:09 
19594817_87            blend.sh            plgrid       1       4      0      4.0GiB           5.6%   99.0%    00:56:24            --     00:14:06     02:00:00   2026-03-11 12:54:09 
19594817_98            blend.sh            plgrid       1       4      0      4.0GiB           6.0%   99.2%    00:56:28            --     00:14:07     02:00:00   2026-03-11 12:54:10 
19594817_67            blend.sh            plgrid       1       4      0      4.0GiB           5.6%   99.1%    00:56:36            --     00:14:09     02:00:00   2026-03-11 12:54:12 
19594817_72            blend.sh            plgrid       1       4      0      4.0GiB           5.4%   99.0%    00:56:36            --     00:14:09     02:00:00   2026-03-11 12:54:12 
19594817_70            blend.sh            plgrid       1       4      0      4.0GiB           5.6%   99.0%    00:56:44            --     00:14:11     02:00:00   2026-03-11 12:54:14 
19594817_79            blend.sh            plgrid       1       4      0      4.0GiB           5.6%   99.0%    00:56:48            --     00:14:12     02:00:00   2026-03-11 12:54:15 
19594817_85            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   99.0%    00:56:48            --     00:14:12     02:00:00   2026-03-11 12:54:15 
19594817_69            blend.sh            plgrid       1       4      0      4.0GiB           5.6%   99.0%    00:56:52            --     00:14:13     02:00:00   2026-03-11 12:54:16 
19594817_75            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   99.1%    00:56:56            --     00:14:14     02:00:00   2026-03-11 12:54:17 
19594817_88            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   99.0%    00:57:04            --     00:14:16     02:00:00   2026-03-11 12:54:19 
19594817_90            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   99.2%    00:57:04            --     00:14:16     02:00:00   2026-03-11 12:54:19 
19594817_76            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   99.1%    00:57:12            --     00:14:18     02:00:00   2026-03-11 12:54:21 
19594817_84            blend.sh            plgrid       1       4      0      4.0GiB           5.6%   99.0%    00:57:24            --     00:14:21     02:00:00   2026-03-11 12:54:24 
19594817_95            blend.sh            plgrid       1       4      0      4.0GiB           5.6%   99.3%    00:57:32            --     00:14:23     02:00:00   2026-03-11 12:54:26 
19594817_78            blend.sh            plgrid       1       4      0      4.0GiB           5.6%   99.1%    00:57:36            --     00:14:24     02:00:00   2026-03-11 12:54:27 
19594817_80            blend.sh            plgrid       1       4      0      4.0GiB           5.5%   99.1%    00:57:36            --     00:14:24     02:00:00   2026-03-11 12:54:27 
19594817_81            blend.sh            plgrid       1       4      0      4.0GiB           5.6%   99.0%    00:57:36            --     00:14:24     02:00:00   2026-03-11 12:54:27
```

### Job Efficiency
From the `hpc-jobs-history` output, the rendering tasks achieved high efficiency, mostly around 95–99%, indicating that the cluster resources were effectively utilized. Sample entries:
- Job 19594817_2 – Efficiency: 95.8%
- Job 19594817_1 – Efficiency: 96.4%
- Job 19594817_7 – Efficiency: 97.7%
- Job 19594817_38 – Efficiency: 98.3%

Average efficiency ≈ 97%.

### CPU-Hours Estimation
We can estimate the total CPU-hours using the actual CPU time (cpu_time) from the `hpc-jobs-history` output.

From the sample data, each task took roughly ~12–14 minutes of CPU time on 4 CPUs. Converting to hours:
- Average CPU time per task ≈ 13 minutes = 0.217 hours
- CPUs per task = 4
- Number of tasks = 100

Total CPU-hours ≈ 0.217 × 4 × 100 ≈ **86.8 CPU-hours**