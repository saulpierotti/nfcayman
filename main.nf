#!/usr/bin/env nextflow

// Nextflow wrapper for https://github.com/zellerlab/cayman
// Author: Saul Pierotti

if (!params.input) error "input parameter is required"
if (!params.outdir) error "outdir parameter is required"

process sort_fastq_paired {
    container "${ workflow.containerEngine == 'singularity' && !task.ext.singularity_pull_docker_container ?
        'https://depot.galaxyproject.org/singularity/pigz:2.8' :
        'biocontainers/pigz:2.8' }"
        
    time "2 hour"
    memory "10 GB"

    input:
        tuple(
            val meta,
            path fq
        )
        
    output:
        tuple(
            val meta,
            path "${meta.sample_id}.${meta.pe_idx}.fq.gz",
        )

    script:
    """
    zcat $fq | paste - - - - | sort -k1,1 -S G ${task.memory.gb}| tr '\t' '\n' | gzip > ${meta.sample_id}.${meta.pe_idx}.fq.gz
    """
}

workflow {
    Channel.of( params.input ).splitCsv().set{ in_ch }
    
    // fail if duplicate sample ids are present
    in_ch.groupTuple().filter{it[1].size() > 1}.subscribe{ error "Duplicate IDs: ${it[0]}" }

    in_ch.map{ 
        ["sample_id": it["sample_id"], "pe_idx": 1],
        it["fastq1"]
    }
    .set{ fq_pe_1 }

    in_ch.map{ 
        ["sample_id": it["sample"], "pe_idx": 2],
        it["fastq2"]
    }
    .set{ fq_pe_2 }
    
    fq_pe_1.mix( fq_pe_2 ).set { fq_pe }
    fq_pe.view()

    //sort_fastq_paired( fq_pe )
    //cayman( sort_fastq.out )
}