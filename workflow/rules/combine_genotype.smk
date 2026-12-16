
rule combine_geno:
    input:
        vcfs = expand("geno/{batch}/chr{chrom}.dose.vcf.gz", batch = ibatch),
    output:
        tabix = "geno/combined/chr{chrom}.dose.vcf.gz",
    params:
        cores = config["cores"]["immerge"],
    benchmark:
        ws_path("benchmarks/combine_geno/{batch}_{chrom}.tsv")
    resources:
        runtime = lambda wc, attempt: attempt * 60,
    script:
        "../scripts/combine_geno.py"
