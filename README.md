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
The following parameters are expected, with more optional (see `nextflow.config`):

```{yaml}
input: "/path/to/samplesheet.csv"
outdir: "/path/to/output/directory"
cayman_annot: "/path/to/file"
cayman_gmgc10_fa: "/path/to/file"
cayman_gmgc10_amb: "/path/to/file"
cayman_gmgc10_ann: "/path/to/file"
cayman_gmgc10_bwt: "/path/to/file"
cayman_gmgc10_pac: "/path/to/file"
cayman_gmgc10_sa: "/path/to/file"
```
The `cayman_annot` and `cayman_gmgc10_*` are passed to Cayman. Consult Cayman documentation for where the relative files can be found.
The various files for `cayman_gmgc10_*` are the fasta (compressed) reference and the relative BWA-MEM index files.

Run as `nextflow run saulpierotti/nfcayman -p params.yaml`.

## Requirements
Requires singularity.