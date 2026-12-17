
rule index_geno:
    input:
        vcf = "geno/{batch}/chr{chrom}.dose.vcf.gz",
    output:
        tabix = "geno/{batch}/chr{chrom}.dose.vcf.gz.tbi",
    params:
        cores = config["cores"]["tabix"],
    benchmark:
        ws_path("benchmarks/index_geno/{batch}_{chrom}.tsv")
    resources:
        runtime = lambda wc, attempt: attempt * 600,
    script:
        "../scripts/index_geno.sh"
