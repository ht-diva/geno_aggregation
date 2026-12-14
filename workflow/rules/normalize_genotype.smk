
rule normalize_geno:
    input:
        vcf = "geno/{batch}/chr{chrom}.dose.vcf.gz",
        ref = config.get("reference"),
    output:
        tabix = "geno/{batch}/chr{chrom}.dose.norm.vcf.gz",
    params:
        cores = config["cores"]["bcftools"],
    benchmark:
        ws_path("benchmarks/normalize_geno/{batch}_{chrom}.tsv")
    resources:
        runtime = lambda wc, attempt: attempt * 60,
    script:
        "../scripts/normalize_geno.sh"
