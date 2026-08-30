# lab2_slurm_intro – Summary

## Task 1 – CPU vs GPU Matrix Multiplication
A Python environment was activated and the second example from `lsc_lab02.ipynb` was executed on the cluster.  
Matrix multiplication performance was tested on CPU and GPU using different matrix sizes (e.g., 1024x1024, 4096x4096, 8192x8192).  
The experiments showed that GPU provides better performance for larger matrices, while for smaller matrices the difference is smaller due to overhead.

AI (ChatGPT) was used to help plan the experiment and interpret results.

---

## Task 2 – Yelp Dataset Analysis
A Python virtual environment was created on `$SCRATCH` and used to run a Jupyter notebook for data analysis.

Environment setup:
```bash
cd $SCRATCH
module load python
python -m venv yelp_env
source yelp_env/bin/activate
```

The Yelp dataset from
`$PLG_GROUPS_STORAGE/plgglscclass/yelp_dataset`
was analyzed using Pandas and visualized with Matplotlib.

Performed analysis included:
- distribution of check-ins by day of the week
- distribution of check-ins by hour
- top businesses with the highest number of check-ins
