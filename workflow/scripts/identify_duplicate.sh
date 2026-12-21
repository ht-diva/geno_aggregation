#!/bin/bash


# Load container
source /exchange/healthds/singularity_functions

set -euo pipefail
export LC_ALL=C


chrom="${snakemake_wildcards[chrom]}"
batch="${snakemake_wildcards[batch]}"
info="${snakemake_input[info]}"
typed_keys="${snakemake_output[typed_keys]}"
typed_positions="${snakemake_output[typed_positions]}"
candidates="${snakemake_output[candidates]}"
remove="${snakemake_output[to_remove]}"
keep="${snakemake_output[to_keep]}"
count="${snakemake_output[counts]}"


# Emit both orientations for each typed allele pair.
bcftools query \
    -i 'INFO/TYPED=1' \
    -f '%CHROM\t%POS\t%REF\t%ALT\n%CHROM\t%POS\t%ALT\t%REF\n' \
    "$info" |
    sort -u > "$typed_keys"

cut -f1,2 "$typed_keys" | uniq > "$typed_positions"

if [[ -s "$typed_positions" ]]; then

    bcftools query \
        -T "$typed_positions" \
        --targets-overlap 0 \
        -i 'INFO/IMPUTED=1 && INFO/TYPED=0' \
        -f '%CHROM\t%POS\t%REF\t%ALT\n' \
        "$info" |
        sort -u > "$candidates"
else
    : > "$candidates"
fi

comm -12 "$typed_keys" "$candidates" > "$remove"
comm -13 "$typed_keys" "$candidates" > "$keep"

n2keep=$(wc -l < "$remove")
n2remove=$(wc -l < "$keep")

printf '%s chr%s: %s imputed allele keys to remove, %s to keep at typed positions\n' \
    "$batch" "$chrom" "$n2keep" "$n2remove"

printf "batch\\tchrom\\timputed_to_remove\\timputed_to_keep\\n" > $count

printf "%s\\t%s\\t%s\\t%s\\n" \
    "$batch" "$chrom" "$n2keep" "$n2remove" >> $count

