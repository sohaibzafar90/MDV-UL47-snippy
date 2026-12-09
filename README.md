# 11_UL47 — MDV BAC short-read alignment & variant calling (Snippy)

Paired-end Illumina reads of BAC clones **2555-deltaUL47** and **2557-UL47deltaNES** are aligned to the reference **1768WT** (`1768 (1232-UL47cGFP)TRL,TRStrimmed`, 161,758 bp) with **Snippy** (BWA-MEM + FreeBayes) to detect SNPs/indels, i.e. unintended changes.

## Structure
```text
11_UL47/
├── installation.sh        # builds project-local environment in Environment/
├── analysis.sh            # pipeline
├── Environment/           # micromamba + snippy_env
├── Raw_data/              # 2555_R1/R2.fastq.gz, 2557_R1/R2.fastq.gz
├── Refseq/                # original Geneious GFF3 (+FASTA) -> 1768WT.fasta, 1768WT.gff
└── results/
    ├── 2555/, 2557/       # Snippy output per sample
    └── MultiQC/           # multiqc_report.html
```

## Run
```bash
bash installation.sh                       
bash analysis.sh 2>&1 | tee analysis.log
```
No `conda activate` needed; `analysis.sh` activates `Environment/snippy_env` itself.

## Tools
Snippy 4.6.0, bwa 0.7.18, freebayes 1.3.6, samtools 1.20, bcftools 1.21, MultiQC 1.35 (Python 3.11).
Exact package list: `Environment/snippy_env.explicit.txt`.
Pins: `snippy=4.6.0`, `samtools=1.20`

## Pipeline
1. Split Geneious GFF3 into `1768WT.fasta` + `1768WT.gff` (renamed `1768WT`).
2. `snippy` per sample, default settings (MAPQ ≥ 60, depth ≥ 10, allele fraction ≥ 0.9, QUAL ≥ 100).
3. `samtools stats` on each BAM.
4. Overlapping GFF features added to each variant → `snps.features.tab`.
5. MultiQC report.

## Key output files (per sample)
| File | Content |
|---|---|
| `snps.features.tab` | variants + overlapping genes/features |
| `snps.tab` / `snps.vcf` | variant calls |
| `snps.bam` | alignment (view in IGV/GeniousPrime with `Refseq/1768WT.fasta` + `.gff`) |
| `snps.consensus.fa` | reference with variants applied |


## Notes
- Snippy cannot detect large deletions/insertions (e.g. missing or extra cassettes); check coverage gaps in `snps.bam` (IGV/GeniousPrime) for those.
