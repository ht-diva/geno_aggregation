#!/usr/bin/env python3

from IMMerge import run_merge_files
from importlib.metadata import version

print(version("IMMerge"))


run_merge_files({
    "--input": snakemake.input["vcfs"],
    "--info":  snakemake.input["infos"], #[ str(str(vcf).replace('.dose.vcf.gz', '.info.gz')) for vcf in snakemake.input["vcfs"] ],
    "--output": snakemake.params["prefix"],
    #"--retained_snp_list": None,
	"--thread": snakemake.params["cores"],
	"--missing": snakemake.params["missing"],
	"--na_rep": '.',
	"--r2_threshold": snakemake.params["r2_limit"],
	"--r2_output": snakemake.params["r2_method"],
	"--r2_offset": snakemake.params["r2_offset"],
	"--duplicate_id": 0,
	"--check_duplicate_id": True,
	"--write_with": "bgzip",
	"--meta_info": 1,
	"--mixed_genotype_status": False,
	"--genotyped_label": "TYPED/TYPED_ONLY",
	"--imputed_label": "IMPUTED",
	"--use_rsid": False,
	"--verbose": False
})

