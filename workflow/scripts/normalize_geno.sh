#!/bin/bash

# load libraries
source /exchange/healthds/singularity_functions


# The -f option will turn on left-alignment and normalization.
# The -N option will not turn on indel normalisation as the -f option normally implies
# The -c warn (w) when incorrect or missing REF allele is encountered. Other options: exit (e), exclude (x), or set/fix (s) bad sites. 
# Note that s can swap alleles and will update genotypes (GT) and AC counts, but will not attempt to fix PL or other fields. 
bcftools norm \
  -c wx \
  -f "${snakemake_input[ref]}" \
  --threads "${snakemake_params[cores]}" \
  -Oz \
  "${snakemake_input[vcf]}" \
  -o "${snakemake_output[vcf]}"


date
echo "Successfully normalized genotype. Now indexing it..."

# Index normalized VCF
tabix -@ "${snakemake_params[cores]}" -p vcf "${snakemake_output[vcf]}"
