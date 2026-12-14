#!/bin/bash

# load libraries
source /exchange/healthds/singularity_functions

# Ensure to have writing permission in odir
tabix -@ "${snakemake_params[cores]}" -p vcf "${snakemake_input[vcf]}"
