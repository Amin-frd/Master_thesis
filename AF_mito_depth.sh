#!/bin/bash
module load bioinfo-tools
module load samtools/1.20

# Create a folder to store all the smtools depth output files
#mkdir -p ../outputs/mito_depth
#This script calculats the average depth of mitogenome
#January 09  2025
#
#
#loop through *.merged.rmdup.merged.realn.rmdup2.bam files for historicl data an *.merged.rmdup.merged.realn.bam files for modern data
#path to the historical files is (/cfs/klemming/projects/supr/sllstore2017093/bees/amin/generode/results/historical/mapping/Bombus_pascuorum-GCA_905332965.1-unmasked.concat.mito.concat.hs37d5/*.merged.rmdup.merged.realn.rmdup2.bam) and path to the modern files is (/cfs/klemming/projects/supr/sllstore2017093/bees/amin/generode/results/modern/mapping/Bombus_pascuorum-GCA_905332965.1-unmasked.concat.mito.concat.hs37d5/*.merged.rmdup.merged.realn.bam)
#the names of output files for the  historical data end with *.merged.rmdup.merged.realn.rmdup2.mitodepth.txt and that of the modern data end  with *.merged.rmdup.merged.realn.mitodepth.txt
#
#Define the output file
   outfile="/cfs/klemming/projects/supr/sllstore2017093/bees/amin/generode/outputs/mito_depth/mito_depth.csv"
   # Write the header to the output file
   #echo "Lab_ID,Average_mito_depth" > "$outfile"

for i in $(find /cfs/klemming/projects/supr/sllstore2017093/bees/amin/generode/results/modern/mapping/Bombus_pascuorum-GCA_905332965.1-unmasked.concat.mito.concat.hs37d5/*.merged.rmdup.merged.realn.bam); do
        sample=$(basename $i | cut -f1 -d.)

    echo "Processing $sample..."
   ## Calculate the average depth of mitogenome
    Average_depth=$(samtools depth -a --min-BQ 30 --min-MQ 25 -H -r HG995285.1 "$i" | awk '{sum+=$3} END {if (NR > 0) print sum/NR; else print 0}')
     
    #Append the result to the output file
    echo "$sample,$Average_depth" >> "$outfile"
done
