
rule create_info:
    input:
        vcf = "geno/{batch}/chr{chrom}.dose.vcf.gz",
    output:
        info = "geno/{batch}/chr{chrom}.info.gz",
    params:
        mix_status = config.get("immerge").get("mixed_genotype_status"),
        lab_typed = config.get("immerge").get("genotyped_label"),
        lab_imputed = config.get("immerge").get("imputed_label"),
        compression = config.get("immerge").get("write_with"),
        rsid = config.get("immerge").get("use_rsid"),
        verbos = config.get("immerge").get("verbos"),
    threads:
        config["cores"]["immerge"],
    benchmark:
        ws_path("benchmarks/create_info/{batch}_chr{chrom}.tsv")
    conda:
        "../envs/immerge.yaml"
    resources:
        runtime = lambda wc, attempt: attempt * 600,
    script:
        "../scripts/write_info.py"
