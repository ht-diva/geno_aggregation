#!/bin/bash


# Load container
source /exchange/healthds/singularity_functions

set -euo pipefail
export LC_ALL=C


chrom="${snakemake_wildcards[chrom]}"
batch="${snakemake_wildcards[batch]}"
info="${snakemake_input[info]}"
input_vcf="${snakemake_input[vcf]}"
output_vcf="${snakemake_output[vcf]}"
typed_keys="${snakemake_output[typed_keys]}"
typed_positions="${snakemake_output[typed_positions]}"
candidates="${snakemake_output[candidates]}"
remove="${snakemake_output[to_remove]}"
keep="${snakemake_output[to_keep]}"
count="${snakemake_output[counts]}"
cpus="${snakemake_params[cores]}"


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


# Remove identified variants from input VCF
[[ -f "$remove" ]] || {
    printf 'Missing removal list: %s\n' "$remove" >&2
    exit 1
}

if [[ -s "$remove" ]]; then
    (
        #workdir=$(mktemp -d)
        #trap 'rm -f -- "$workdir/remove.tsv.gz" "$workdir/remove.tsv.gz.tbi" "$workdir/remove.hdr"; rmdir -- "$workdir"' EXIT
        targets="${remove}.gz"

        # Tabix needs numeric position order within each chromosome.
        LC_ALL=C sort -t $'\t' -k1,1 -k2,2n "$remove" |
            sed 's/$/\t1/' |
            bgzip -c > "$targets"

        tabix -s 1 -b 2 -e 2 "$targets"

        printf '%s\n' \
            '##INFO=<ID=IMM_REMOVE,Number=0,Type=Flag,Description="Matched the pre-IMMerge removal list">' \
            > "${remove}.hdr"

        bcftools annotate \
          -a "$targets" \
          -h "${remove}.hdr" \
          -c CHROM,POS,REF,ALT,INFO/IMM_REMOVE \
          --threads "$cpus" \
          -Ou "$input_vcf" |
          bcftools view -e 'N_ALT=1 && INFO/IMM_REMOVE=1 && INFO/IMPUTED=1 && INFO/TYPED=0' -Ou |
          bcftools annotate \
            -x INFO/IMM_REMOVE \
            -Oz \
            -W=tbi \
            --threads "$cpus" \
            -o "$output_vcf"
    )
else
    printf 'No variants to remove. Using original VCF: %s\n' "$input_vcf"
    #bcftools view -Oz -W=tbi -o "$output_vcf" "$input_vcf"
fi

printf 'Filtered and indexed %s\n' "$output_vcf"
