#!/bin/bash
set -e

# Analysis Script for MDV UL47_TEG5 BAC clones using Snippy 
# 2555 (delta_UL47) and 2557 (UL47_deltaNES)
cd "$(dirname "$0")"

# Rename Samples in Raw_data/
# cd Raw_data
# mv 2555_*_R1_*.fastq.gz 2555_R1.fastq.gz
# mv 2555_*_R2_*.fastq.gz 2555_R2.fastq.gz
# mv 2557_*_R1_*.fastq.gz 2557_R1.fastq.gz
# mv 2557_*_R2_*.fastq.gz 2557_R2.fastq.gz
# cd ..

# Rename Reference in Refseq/
cd Refseq
# Separate the combined GFF3 reference into FASTA sequence and GFF annotations (Renamed to 1768WT)
awk '{sub(/\r$/,""); gsub(/1768%20\(1232-UL47cGFP\)TRL%2CTRStrimmed/,"1768WT")} /^##FASTA$/{f=1;next} f{print > "1768WT.fasta";next} {print > "1768WT.gff"}' "1768 (1232-UL47cGFP)TRL,TRStrimmed.gff"
cd ..

# Activate Environment (project-local, see installation.sh)
eval "$(Environment/bin/micromamba shell hook -s bash)"
micromamba activate "$PWD/Environment/snippy_env"

echo "Analysis started at $(date)"

# Folder Setup
mkdir -p results/MultiQC

# 1. Run Snippy for each sample
for SAMPLE_ID in 2555 2557; do
    echo "Processing $SAMPLE_ID..."

    # Run Snippy (Alignment + Calling)
    # Output dir: results/2555, results/2557
    snippy --cpus 8 --outdir results/$SAMPLE_ID --force \
           --ref Refseq/1768WT.fasta \
           --R1 Raw_data/${SAMPLE_ID}_R1.fastq.gz \
           --R2 Raw_data/${SAMPLE_ID}_R2.fastq.gz

    # Mapping statistics for MultiQC
    samtools stats results/$SAMPLE_ID/snps.bam > results/$SAMPLE_ID/snps.stats.txt

    # Add overlapping GFF features (gene, CDS, repeat...) to each variant -> snps.features.tab
    awk -F'\t' -v OFS='\t' 'NR==FNR{ if($0!~/^#/ && NF>=9 && $3!~/^(region|source|primer_bind|extracted region|Editing History)/){ n++; s[n]=$4; e[n]=$5; nm="unnamed"; if(match($9,/Name=[^;]*/)) nm=substr($9,RSTART+5,RLENGTH-5); gsub(/%2C/,",",nm); gsub(/%0A/,"",nm); lab[n]=$3":"nm } next }
        FNR==1{print $0,"FEATURES"; next}
        { st=$2; en=$2+length($4)-1; f=""; for(i=1;i<=n;i++) if(s[i]<=en && e[i]>=st) f=f (f?"; ":"") lab[i]; print $0,(f?f:"intergenic") }' \
        Refseq/1768WT.gff results/$SAMPLE_ID/snps.tab > results/$SAMPLE_ID/snps.features.tab
done


# 2. Final Report
multiqc --force --dirs --dirs-depth 1 results -o results/MultiQC

echo "Analysis completed at $(date)"
