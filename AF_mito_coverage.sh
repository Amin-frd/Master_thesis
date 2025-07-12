#!/bin/bash
module load bioinfo-tools
module load samtools/1.20

#This script calculats the coverage of mitogenome
#January 17  2025

# Create a folder to store all the smtools coverage output files
#mkdir -p /cfs/klemming/projects/supr/sllstore2017093/bees/amin/generode/outputs/mito_coverage
#
#
#loop through *.merged.rmdup.merged.realn.rmdup2.bam files for historicl data an *.merged.rmdup.merged.realn.bam files for modern data
#path to the historical files is (/cfs/klemming/projects/supr/sllstore2017093/bees/amin/generode/results/historical/mapping/Bombus_pascuorum-GCA_905332965.1-unmasked.concat.mito.concat.hs37d5/*.merged.rmdup.merged.realn.rmdup2.bam) and path to the modern files is (/cfs/klemming/projects/supr/sllstore2017093/bees/amin/generode/results/modern/mapping/Bombus_pascuorum-GCA_905332965.1-unmasked.concat.mito.concat.hs37d5/*.merged.rmdup.merged.realn.bam)
#
#Define the output file
   outfile="/cfs/klemming/projects/supr/sllstore2017093/bees/amin/generode/outputs/mito_coverage/mito_coverage.txt"
   # Write the header to the output file.rname:
   # Reference name/chromosome
   #startpos: Start position
   #endpos: End position(or sequence length)
   #numreads: Number reads	aligned	to the region (after filtering)
   #covbase: Number of covered bases with	depth >= 1
   #coverage: Percentage of covered bases [0..100]
   #meandepth: Mean	depth of coverage
   #meanbaseq: Mean	baseQ in covered region
   #meanmapq: Mean	mapQ of	selected reads
echo -e "Lab_ID\trname\tstartpos\tendpos\tnumreads\tcovbases\tcoverage\tmeandepth\tmeanbaseq\tmeanmapq" > "$outfile"

for i in $(find /cfs/klemming/projects/supr/sllstore2017093/bees/amin/generode/results/modern/mapping/Bombus_pascuorum-GCA_905332965.1-unmasked.concat.mito.concat.hs37d5/*.merged.rmdup.merged.realn.bam); do
        sample=$(basename $i | cut -f1 -d.)

    echo "Processing $sample..."
   ## Calculate the average depth of mitogenome
    Coverage=$(samtools coverage --min-BQ 30 --min-MQ 25 -H -r HG995285.1 "$i")

    #Append the result to the output file
    echo "$sample\t$Coverage" >> "$outfile"
done
~

