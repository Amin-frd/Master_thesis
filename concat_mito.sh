#!/bin/bash -l
#SBATCH -A naiss2024-22-434
#SBATCH -p shared
#SBATCH -n 1
#SBATCH -t 00:30:00
#SBATCH -J concat_mitogenomes
#SBATCH --output=archive/%x/%j.out



#This script makes the concatanate FASTA file of the mitogenomes in one file.
#Provided by Isabella Feinosaur modified by Michael Mitschke and Amin Farhadi
#Feb 2025


#Define the out directory
OUTPUT='/path/to/the/file/All_FASTA_in_one.fa'

#The basename includes the name of the sample and the information about the quality
#
#
for i in $(find /path/to/the/files/fastaz/*.fa.gz) ; do
       sample=$i
       name=$(basename $i | cut -f1 -d ".")
    echo "Processing $name..."

    echo ">$name" >> $OUTPUT
    zgrep -v ">" "$sample" >> $OUTPUT
done



