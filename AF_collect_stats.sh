#!/bin/bash -l
#SBATCH -A naiss2024-22-434 
#SBATCH -p shared
#SBATCH -c 1
#SBATCH -t 03:00:00
#SBATCH --mem=21G
#SBATCH -J AF_collect_seq_stats
#SBATCH --output=archive/%x/%j.out



#This script collects the Lab ID, number of reads mapped only to bumblebee genome, number of unique reads after removing duplicates, number of the filtered reads, filtered depth, information about the read length and filtered depth. It starts with processing the sorted.bam files that only have the bumblebee genome. It is used to compare the stats of different libraries of a sample.
#Michael Mitschke and Amin Farhadi
#April 2025

#provide the script with the path to the unmeged BAM files
# Run with:
# for i in $(cat AF_test_bampath.txt); do sbatch AF_collect_stats.sh $i; done

#Install the softwares
ml bioinfo-tools
ml samtools/1.20

#Provide the path to *.beepart.bam
bam_files=$1

#path to the folder containing the bam files
bam_folder="/cfs/klemming/projects/supr/sllstore2017093/bees/amin/generode/results/historical/mapping/Bombus_pascuorum-GCA_905332965.1-unmasked.concat.mito.concat.hs37d5/length_filtered_AF_sorted_bams"


#provide the path to the bed file of the reference genome
BED="/cfs/klemming/projects/supr/sllstore2017093/bees/references/Bombus_pascuorum-GCA_905332965.1-unmasked.concat.mito.concat.hs37d5.repma.bed"

#path to the scripts for removing duplicates
path_rmdup="/cfs/klemming/projects/snic/sllstore2017093/bees/amin/generode/workflow/scripts"

#provide the path to the final csv file to collect the results
OUT="/cfs/klemming/projects/supr/sllstore2017093/bees/amin/generode/stats/AF_sequencing_stats_test_minrl28.csv"

raw_reads="/cfs/klemming/projects/supr/sllstore2017093/bees/amin/generode/data/raw_reads_symlinks/historical/stats"

trimming="/cfs/klemming/projects/supr/sllstore2017093/bees/amin/generode/data/raw_reads_symlinks/historical/stats"

ID=$(basename $bam_files | cut -f1 -d"_")
treatment=$(basename $bam_files | cut -f2 -d"_")
id=$(basename $bam_files | cut -f1 -d".")

RAW_reads=$(grep "Total Sequences" $raw_reads/${id}_R1_fastqc/fastqc_data.txt | awk '{print$3}') || echo "No raw fastqc data found"

mapped_reads=$(samtools view -c -F 4 $bam_files)

merged_reads=$(grep "Total Sequences" $trimming/${id}_*_trimmed_merged_fastqc/fastqc_data.txt | awk '{print$3}') || echo "No merged fastqc data found"

# Proportion of raw reads that are mapped (endogenous)
ENDOGENOUS=$(awk "BEGIN {printf \"%.5f\", $mapped_reads / $RAW_reads * 100}")

#Proportion of merged reads that are mapped (merged endogenous)
MERGED_ENDOGENOUS=$(awk "BEGIN {printf \"%.5f\", $mapped_reads / $merged_reads *100}")

#provide the path to rmdup bam files
rmdup_BAM="$bam_folder/${id}.minrl28.beepart.rmdup.bam"
#remove the duplicates
samtools view -@ 6 -h $bam_files | python3 $path_rmdup/samremovedup.py | samtools view -b -o $rmdup_BAM
unique_reads=$(samtools view -c -F 1028 $rmdup_BAM)

#provide the path and the extention of filtered bam files
#FILTERED_BAM="$bam_folder/${ID}.beepart.rmdup.MQ25.bam"
samtools index $rmdup_BAM 
filtered_reads=$(samtools view -c -F 1028 --regions-file $BED --min-MQ 25 $rmdup_BAM)

# Proportion of mapped reads that are unique (complexity)
COMPLEXITY=$(awk "BEGIN {printf \"%.5f\", $unique_reads / $mapped_reads * 100}")

# proportion of mapped reads that remain after filtering
GRR=$(awk "BEGIN {printf \"%.5f\", $filtered_reads / $mapped_reads * 100}")

UNFILTERED_depth=$(samtools depth -a $rmdup_BAM | awk '{sum+=$3} END { print sum/NR }' | awk '{print $1}')

FILTERED_depth=$(samtools depth -a --min-MQ 25 --min-BQ 30 -b $BED $rmdup_BAM | awk '{sum+=$3} END { print sum/NR }' | awk '{print$1}')

read_lengths=$(samtools view --min-MQ 25 -F 1028 $rmdup_BAM | awk '{print length($10)}')

RL_mean=$(echo "$read_lengths" | awk '{sum+=$1} END {print sum/NR}')

RL_max=$(echo "$read_lengths" | sort -n | tail -1)

RL_min=$(echo "$read_lengths" | sort -n | head -1)

RL_median=$(echo "$read_lengths" | sort -n | awk '{a[NR]=$1} END {if (NR % 2 == 1) {print a[(NR + 1) / 2]} else {print (a[NR / 2] + a[NR / 2 + 1]) / 2}}')

FILTERED_breadth=$(samtools depth -a --min-MQ 25 --min-BQ 30 -b $BED $rmdup_BAM | awk '$3 >= 1 {covered++} {total++} END {print (covered/total) * 100}')

UNFILTERED_breadth=$(samtools depth -a $rmdup_BAM | awk '$3 >= 1 {covered++} {total++} END {print (covered/total) * 100}')

#Add the values to the final CSV file
#Add a header to the columns of the final file
if [ ! -f $OUT ]; then
	echo -e "ID,TREATMENT,RAW_reads,MAPPED_reads,Endogenous,UNIQUE_reads,Filtered_reads,COMPLEXITY,GRR,UNFILTERED_depth,FILTERED_depth,RL_mean,RL_max,RL_min,RL_median,FILTERED_breadth,UNFILTERED_breadth,MERGED_Endogenous" > $OUT
fi
echo -e "$ID,$treatment,$RAW_reads,$mapped_reads,$ENDOGENOUS,$unique_reads,$filtered_reads,$COMPLEXITY,$GRR,$UNFILTERED_depth,$FILTERED_depth,$RL_mean,$RL_max,$RL_min,$RL_median,$FILTERED_breadth,$UNFILTERED_breadth,$MERGED_ENDOGENOUS" >> $OUT
