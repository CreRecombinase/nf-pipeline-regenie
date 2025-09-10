#!/usr/bin/env nextflow
/*
========================================================================================
    nf-pipeline-regenie
========================================================================================
    GitHub : https://github.com/HTGenomeAnalysisUnit/nf-pipeline-regenie
    Author : Edoardo Giacopuzzi
    ---------------------------
*/

nextflow.enable.dsl = 2
import java.text.SimpleDateFormat
include { validateParameters; paramsSummaryLog } from 'plugin/nf-schema'

/*
======================================================================
    INITIALIZATION
======================================================================
*/

// Validate parameters against nextflow_schema.json
validateParameters()

if ((params.regenie_range != '' || params.regenie_extract_snps != '') && params.step2_gwas_split ) {
  log.error "You cannot set regenie_range or regenie_extract_snps when step2_gwas_split is active"
  exit 1
}

if ((params.regenie_range != '' || params.regenie_extract_genes != '') && params.step2_rarevar_split ) {
  log.error "You cannot set regenie_range or regenie_extract_genes when step2_rarevar_split is active"
  exit 1
}

//Set output and logs directories
if(params.outdir == null) {
  outdir = "${params.project}_output"
} else {
  outdir = "${params.outdir}"
}

if (params.master_log_dir == null) {
  master_log_dir = "${outdir}"
} else {
  master_log_dir = "${params.master_log_dir}"
}

include { PREPARE_PROJECT       } from './workflows/prepare_project'
include { RUN_VARIANT_ANALYSIS  } from './workflows/variant_analysis'

/*
======================================================================
    WORKFLOW
======================================================================
*/

workflow {
  //==== SET WORKFLOW runName ====
  workflow.runName = "${params.project}-${workflow.runName}"

  //==== SUMMARY OF SUPPLIED PARAMETERS ====
  log.info paramsSummaryLog(workflow)

  //==== PREPARE PROJECT INPUTS ====
  PREPARE_PROJECT()

  //==== RUN NF-GWAS ====
  // project_data = [project_id, pheno_file, pheno_meta(cols, binary, model), covar_file, covar_meta(cols, cat_cols)]
  RUN_VARIANT_ANALYSIS(PREPARE_PROJECT.out.project_data, PREPARE_PROJECT.out.input_validation_logs)
    
}
