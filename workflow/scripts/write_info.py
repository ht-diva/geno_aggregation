#!/usr/bin/env python3

from IMMerge import write_info
from pathlib import Path
from importlib.metadata import version

print(f"IMMerge version: {version('IMMerge')}")

output = Path(snakemake.output["info"])

write_info({
    "--input": [str(snakemake.input["vcf"])],
    "--output_dir": str(output.parent),
	"--output_fn": output.name,
	"--mixed_genotype_status": str(snakemake.params["mix_status"]),
	"--genotyped_label": str(snakemake.params["lab_typed"]),
	"--imputed_label": str(snakemake.params["lab_imputed"]),
	"--write_with": str(snakemake.params["compression"]),
	"--use_rsid": str(snakemake.params["rsid"]),
	"--verbose": str(snakemake.params["verbos"]),
	"--thread": str(snakemake.threads)
})
