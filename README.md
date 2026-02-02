# nfcayman

This is a thin Nextflow wrapper around the Cayman tool for metagenomics CAZymes profiling.
Cayman: https://github.com/zellerlab/cayman.

For now only PE input is implemented. Expects a samplesheet formatted as:

```
sample_id,fastq1,fastq2
sample1,/path/to/sample1_1.fastq.gz,/path/to/sample1_1.fastq.gz
sample2,/path/to/sample2_1.fastq.gz,/path/to/sample2_1.fastq.gz
```

Sample IDs must not be duplicated. It first sorts the fastq files by read name so that BWA does not fail and then runs Cayman.
The following parameters are expected and recognised:

```{yaml}
input: "/path/to/samplesheet.csv"
outdir: "/path/to/output/directory"
```

Run as `nextflow run saulpierotti/nfcayman -p params.yaml`. Note: requires singularity.