
rule combine_geno:
    input:
        vcfs = [
            "/processing_data/shared_datasets/plasma_proteome/interval/genotypes/b38_TOPMED_imputed/unfiltered/batch_a/chr{chrom}.dose.vcf.gz",
            "/processing_data/shared_datasets/plasma_proteome/interval/genotypes/b38_TOPMED_imputed/unfiltered/batch_b/chr{chrom}.dose.vcf.gz",
        ],
        infos = [
            "/processing_data/shared_datasets/plasma_proteome/interval/genotypes/b38_TOPMED_imputed/unfiltered/batch_a/chr{chrom}.info.gz",
            "/processing_data/shared_datasets/plasma_proteome/interval/genotypes/b38_TOPMED_imputed/unfiltered/batch_b/chr{chrom}.info.gz",
        ],
    output:
        "geno/combined/chr{chrom}.dose.vcf.gz",
    params:
        cores = config.get("cores").get("immerge"),
        missing = config.get("immerge").get("missing"),
        r2_limit = config.get("immerge").get("r2_threshold"),
        r2_method = config.get("immerge").get("r2_output"),
        r2_offset = config.get("immerge").get("r2_offset"),
    benchmark:
        ws_path("benchmarks/combine_geno/chr{chrom}.tsv")
    conda:
        "../envs/immerge.yaml"
    resources:
        runtime = lambda wc, attempt: attempt * 60,
    script:
        "../scripts/combine_batches.py"
