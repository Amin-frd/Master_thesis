#!/bash/bin




#This script counts the number of reads and N sites in the Fasta files of mitogenome. Amin Farhadi Feb 2025
#
#
#

	   outfile="/cfs/klemming/projects/supr/sllstore2017093/bees/amin/generode/outputs/mito_fasta_counts.csv"
   # Write the header to the output file
 echo "LabID,Total_reads,N_sites" > "$outfile"

for i in $(find /cfs/klemming/projects/supr/sllstore2017093/bees/amin/generode/AF_mito/fastaz/*.fa.gz); do
        sample=$(basename $i | cut -f1 -d.)

    echo "Processing $sample..."

    #Calculate the total number of reads per sample
    Total=$(zcat "$i" | wc -m)
    #Count the number of N sites per sample
    N=$(zcat "$i" | grep -i -o "n" | wc -l)

    #Append the result to the output file
    echo "$sample,$Total,$N" >> "$outfile"
done

