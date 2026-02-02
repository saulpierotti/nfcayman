#!/usr/bin/env nextflow

// Nextflow wrapper for https://github.com/zellerlab/cayman
// Author: Saul Pierotti

if (!params.input) log.error "'input' parameter is required"
if (!params.outdir) log.error "'outdir' parameter is required"
if (!params.cayman_annot) log.error "'cayman_annot' parameter is required"
if (!params.cayman_gmgc10_fa ) log.error "'cayman_gmgc10_fa' parameter is required"
if (!params.cayman_gmgc10_amb) log.error "'cayman_gmgc10_amb' parameter is required"
if (!params.cayman_gmgc10_ann) log.error "'cayman_gmgc10_ann' parameter is required"
if (!params.cayman_gmgc10_bwt) log.error "'cayman_gmgc10_bwt' parameter is required"
if (!params.cayman_gmgc10_pac) log.error "'cayman_gmgc10_pac' parameter is required"
if (!params.cayman_gmgc10_sa ) log.error "'cayman_gmgc10_sa' parameter is required"

process bbmap_repair {
    time { 1.h * task.attempt }
    memory { 10.GB * task.attempt }

    container "${ workflow.containerEngine == 'singularity' && !task.ext.singularity_pull_docker_container ?
        'https://community-cr-prod.seqera.io/docker/registry/v2/blobs/sha256/5a/5aae5977ff9de3e01ff962dc495bfa23f4304c676446b5fdf2de5c7edfa2dc4e/data' :
        'community.wave.seqera.io/library/bbmap_pigz:07416fe99b090fa9' }"
    
    publishDir "${params.outdir}/bbmap_repair", mode: 'copy'
    
    input:
        tuple(
            val(meta),
            path(fq1),
            path(fq2)
        )
        
    output:
        tuple(
            val(meta),
            path("${meta.id}.repaired.1.fq.gz"),
            path("${meta.id}.repaired.2.fq.gz")
        )

    script:
    """
    repair.sh -Xmx${task.memory.toGiga()}g threads=${task.cpus} in=$fq1 in2=$fq2 out=${meta.id}.repaired.1.fq.gz out2=${meta.id}.repaired.2.fq.gz
    """
}

process cayman {
    container "docker://ghcr.io/zellerlab/cayman:latest"

    time { 1.h * task.attempt }
    memory { 50.GB * task.attempt }
    
    publishDir "${params.outdir}", mode: 'copy'
    
    input:
        tuple(
            val(meta),
            path(fq1),
            path(fq2)
        )
        path(annot)
        path(gmgc10_fa)
        path(gmgc10_amb)
        path(gmgc10_ann)
        path(gmgc10_bwt)
        path(gmgc10_pac)
        path(gmgc10_sa )
        
    output:
        tuple(
            val(meta),
            path("${meta.id}.aln_stats.txt.gz"),
            path("${meta.id}.cazy.txt.gz"),
            path("${meta.id}.gene_counts.txt.gz")
        )

    script:
    """
    cayman profile \\
        -1 $fq1 \\
        -2 $fq2 \\
        --out_prefix $meta.id \\
        $annot \\
        $gmgc10_fa
    """
}

workflow {
    Channel.fromPath( params.input ).splitCsv(header: true).set{ in_ch }
    cayman_annot = file( params.cayman_annot )
    cayman_gmgc10_fa  = file( params.cayman_gmgc10_fa  )
    cayman_gmgc10_amb = file( params.cayman_gmgc10_amb )
    cayman_gmgc10_ann = file( params.cayman_gmgc10_ann )
    cayman_gmgc10_bwt = file( params.cayman_gmgc10_bwt )
    cayman_gmgc10_pac = file( params.cayman_gmgc10_pac )
    cayman_gmgc10_sa  = file( params.cayman_gmgc10_sa  )
    
    // fail if duplicate sample ids are present
    in_ch.map{ [ it.sample_id, it.fastq1, it.fastq2 ] }.groupTuple().filter{it[1].size() > 1}.subscribe{ log.error "Duplicate IDs: ${it[0]}" }
    in_ch.map{ 
        [ ["id": it["sample_id"]], it["fastq1"], it["fastq2"] ]
    }
    .set{ in_ch }
    bbmap_repair ( in_ch )
    cayman( bbmap_repair.out, cayman_annot, cayman_gmgc10_fa, cayman_gmgc10_amb, cayman_gmgc10_ann, cayman_gmgc10_bwt, cayman_gmgc10_pac, cayman_gmgc10_sa )
}