
rule remove_duplicates:
    input:
        vcf = get_geno,
        info = get_info,
    output:
        vcf = "geno/{batch}/filtered/chr{chrom}.dose.filtered.vcf.gz",
        tabix = "geno/{batch}/filtered/chr{chrom}.dose.filtered.vcf.gz.tbi",
        typed_keys = "geno/duplicate/{batch}/chr{chrom}_typed_allele_keys.tsv",
        typed_positions = "geno/duplicate/{batch}/chr{chrom}_typed_positions.tsv",
        candidates = "geno/duplicate/{batch}/chr{chrom}_imputed_candidates.tsv",
        to_remove = "geno/duplicate/{batch}/chr{chrom}_imputed_to_remove.tsv",
        to_keep = "geno/duplicate/{batch}/chr{chrom}_imputed_to_keep.tsv",
        counts = "geno/duplicate/stats/{batch}_chr{chrom}_variant_counts.tsv",
    params:
        cores = config["cores"]["bcftools"],
    benchmark:
        ws_path("benchmarks/remove_duplicates/{batch}_chr{chrom}.tsv")
    resources:
        runtime = lambda wc, attempt: attempt * 60,
    script:
        "../scripts/identify_duplicate.sh"
