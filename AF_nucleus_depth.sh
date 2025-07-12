#!/bin/bash
module load bioinfo-tools
module load samtools/1.20

# Create a folder to store all the smtools depth output files
  #mkdir -p cfs/klemming/projects/supr/sllstore2017093/bees/amin/generode/outputs/nucleus_depth
#This script calculats the average depth of nucleus
#January 24  2025
#
#
#loop through *.merged.rmdup.merged.realn.rmdup2.bam files for historicl data an *.merged.rmdup.merged.realn.bam files for modern data
#path to the historical files is (/cfs/klemming/projects/supr/sllstore2017093/bees/amin/generode/results/historical/mapping/Bombus_pascuorum-GCA_905332965.1-unmasked.concat.mito.concat.hs37d5/*.merged.rmdup.merged.realn.rmdup2.bam) and path to the modern files is (/cfs/klemming/projects/supr/sllstore2017093/bees/amin/generode/results/modern/mapping/Bombus_pascuorum-GCA_905332965.1-unmasked.concat.mito.concat.hs37d5/*.merged.rmdup.merged.realn.bam)
#the names of output files for the  historical data end with *.merged.rmdup.merged.realn.rmdup2.mitodepth.txt and that of the modern data end  with *.merged.rmdup.merged.realn.mitodepth.txt
#
#Define the output file
 outfile="/cfs/klemming/projects/supr/sllstore2017093/bees/amin/generode/outputs/nucleus_depth/nucleus_depth.csv"

   # Write the header to the output file

#echo "Lab_ID,Average_nucleus_depth" > "$outfile"

for i in $(find /cfs/klemming/projects/supr/sllstore2017093/bees/amin/generode/results/modern/mapping/Bombus_pascuorum-GCA_905332965.1-unmasked.concat.mito.concat.hs37d5/*.merged.rmdup.merged.realn.bam); do
        sample=$(basename $i | cut -f1 -d.)

    	echo "Processing $sample..."
   # Calculate total depth and position count across all chromosomes
    total_sum=0
    total_count=0

for chr in chr_1 chr_2 chr_3 chr_4 chr_5 chr_6 chr_7 chr_8 chr_9 chr_10 chr_11 chr_12 chr_13 chr_14 chr_15 chr_16 chr_17 chr_CAJOSQ010000004 chr_CAJOSQ010000005 chr_CAJOSQ010000006 chr_CAJOSQ010000007 chr_CAJOSQ010000008 chr_CAJOSQ010000009 chr_CAJOSQ010000010 chr_CAJOSQ010000011 chr_CAJOSQ010000012 chr_CAJOSQ010000013 chr_CAJOSQ010000014 chr_CAJOSQ010000015 chr_CAJOSQ010000016 chr_CAJOSQ010000017 chr_CAJOSQ010000018 chr_CAJOSQ010000019 chr_CAJOSQ010000020 chr_CAJOSQ010000021 chr_CAJOSQ010000022 chr_CAJOSQ010000023 chr_CAJOSQ010000024 chr_CAJOSQ010000025 chr_CAJOSQ010000026 chr_CAJOSQ010000027 chr_CAJOSQ010000028 chr_CAJOSQ010000029 chr_CAJOSQ010000030 chr_CAJOSQ010000031 chr_CAJOSQ010000032 chr_CAJOSQ010000033 chr_CAJOSQ010000034 chr_CAJOSQ010000035 chr_CAJOSQ010000036 chr_CAJOSQ010000037 chr_CAJOSQ010000038 chr_CAJOSQ010000039 chr_CAJOSQ010000040 chr_CAJOSQ010000041 chr_CAJOSQ010000042 chr_CAJOSQ010000043 chr_CAJOSQ010000044 chr_CAJOSQ010000045 chr_CAJOSQ010000046 chr_CAJOSQ010000047 chr_CAJOSQ010000048 chr_CAJOSQ010000049 chr_CAJOSQ010000050 chr_CAJOSQ010000051 chr_CAJOSQ010000052 chr_CAJOSQ010000053 chr_CAJOSQ010000054 chr_CAJOSQ010000055 chr_CAJOSQ010000056 chr_CAJOSQ010000057 chr_CAJOSQ010000058 chr_CAJOSQ010000059 chr_CAJOSQ010000060 chr_CAJOSQ010000061 chr_CAJOSQ010000062 chr_CAJOSQ010000063 chr_CAJOSQ010000064 chr_CAJOSQ010000001 chr_CAJOSQ010000002 chr_CAJOSQ010000003; do	

        result=$(samtools depth -a --min-BQ 30 --min-MQ 25 -H -r $chr "$i" | \
                 awk '{sum+=$3} END {print sum, NR}')
        sum=$(echo $result | cut -d' ' -f1)
        count=$(echo $result | cut -d' ' -f2)

        # Accumulate the sums and counts
        total_sum=$((total_sum + sum))
        total_count=$((total_count + count))
    done

    # Compute the overall average depth for the sample
    if [ $total_count -gt 0 ]; then
        Average_depth=$(echo "scale=2; $total_sum / $total_count" | bc)
    else
        Average_depth=0
    fi

    #Append the result to the output file
    echo "$sample,$Average_depth" >> "$outfile"
done

