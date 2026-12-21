
from pathlib import Path
import pandas as pd
import os
import math

# Define input for the rules
#lb = pd.read_csv(config["region_file"])

# Create locus column
#lb["locus"] = (
#    lb["chr"].astype(str) + "_" +
#    lb["start"].astype(str) + "_" +
#    lb["end"].astype(str)
#)

#data = (
#    lb[["locus", "chr", "start", "end"]]
#    .set_index("locus", drop=False)
#    .sort_index()
#)

ichrom = sorted(config["chroms"])
ibatch = sorted(config["batches"])

def ws_path(file_path):
    return str(Path(config.get("workspace"), file_path))


def get_info(wildcards):
    path = config.get("geno_path")
    filename = f"{path}/{wildcards.batch}/chr{wildcards.chrom}.info.gz"
    return str(Path(filename))

def out_path(file_path):
    return str(Path(config.get("vcf_path"), file_path))

# return genotype
def get_geno(wildcards):
    chrom = data.loc[wildcards.locus, "chr"]
    path = config.get("vcf_path")
    filename = f"{path}/chr{chrom}.vcf.gz"
    return str(Path(filename))


