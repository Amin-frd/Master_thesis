#!/bin/bash
#SBATCH -A naiss2025-5-78
#SBATCH -p shared
#SBATCH -c 6
#SBATCH -t 0-1:00:00
#SBATCH --job-name BAMfiltering
#SBATCH --output=archive/slurm_%x_%j.out        # standard output. x=job name, j=job ID (-o)
#SBATCH --error=archive/slurm_%x_%j.out # error output. x=job name, j=job ID (-e)



#This script excludes the human regions from the BAM files
# written by Amin Farhadi and Lars Littman March 2025

module load bioinfo-tools
module load samtools/1.20

#Provide the path to a text file containing the names of contigs/chromosomes that you want to keep. !One name per line!
Regions='/cfs/klemming/projects/supr/sllstore2017093/bees/amin/generode/additional/chr_list.txt'

OUTDIR='/cfs/klemming/projects/supr/sllstore2017093/bees/amin/generode/results/historical/mapping/Bombus_pascuorum-GCA_905332965.1-unmasked.concat.mito.concat.hs37d5'

for i in $(find /cfs/klemming/projects/supr/sllstore2017093/bees/amin/generode/results/historical/mapping/Bombus_pascuorum-GCA_905332965.1-unmasked.concat.mito.concat.hs37d5/AF*.sorted.bam); do
       sample=$(basename $i | cut -f1 -d.)
	#INFO=$(basename $i .bam | awk -F. '{OFS="."; $1=""; sub(/^\./, ""); print}')


	echo "Processing $sample..."


	samtools view -b $i $(cat $Regions) >> $OUTDIR/$sample.beepart.sorted.bam

done

#while read bamfile regionfile; do
   #echo "Processing BAM: '$bamfile' with Regions: '$regionfile'"
    #output_file="$OUTDIR/$(basename "${bamfile%.bam}_NoHuman.bam")"
    #bcftools view --regions-file "$regionfile" -o "$output_file" "$bamfile"
#done < $Regions

