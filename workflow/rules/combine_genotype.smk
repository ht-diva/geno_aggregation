
rule combine_geno:
    input:
        vcfs = [
            "/scratch/dariush.ghasemi/projects/geno_aggregation/geno/batch_a/chr{chrom}_renamed.vcf.gz",
            "/scratch/dariush.ghasemi/projects/geno_aggregation/geno/batch_b/chr{chrom}_renamed.vcf.gz",
        ],
        infos = [
            "/scratch/dariush.ghasemi/projects/geno_aggregation/geno/batch_a/chr{chrom}_renamed.info.gz",
            "/scratch/dariush.ghasemi/projects/geno_aggregation/geno/batch_b/chr{chrom}_renamed.info.gz",
        ],
    output:
        "geno/combined/chr{chrom}.dose.vcf.gz",
    params:
        prefix = lambda wc, output: str(output).removesuffix(".vcf.gz"),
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
