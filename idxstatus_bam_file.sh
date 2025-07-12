#!/bin/bash
module load bioinfo-tools
module load samtools/1.20

# Create a folder to store all the idxstats output files
#mkdir -p path_to_the_directory/idxstats_alloutput
#
#
#
#loop through *.merged.rmdup.merged.realn.rmdup2.bam files for historicl data or *.merged.rmdup.merged.realn.bam files for modern data
#the names of output files for the  historical data end with *.merged.rmdup.merged.realn.rmdup2.idxstats.txt and that of the modern data end  with *.merged.rmdup.merged.realn.idxstats.txt 
#

for i in $(ls /cfs/klemming/projects/supr/sllstore2017093/bees/amin/generode/results/modern/mapping/Bombus_pascuorum-GCA_905332965.1-unmasked.concat.mito.concat.hs37d5/*.merged.rmdup.merged.realn.bam); do    
	sample=$(basename $i | cut -f1 -d.)
     	
	outfile="/cfs/klemming/projects/supr/sllstore2017093/bees/amin/generode/outputs/idxstats_alloutput/$sample.merged.rmdup.merged.realn.idxstats.txt"
    echo "Processing $sample..."
    samtools view -q 25 -h "$i" | samtools idxstats - > "$outfile"  # Save output to the folder
done


# samtools view -q 25 -h BAM | samtools idxstats - > file
