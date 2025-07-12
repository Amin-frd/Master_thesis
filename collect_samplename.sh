!/bash/bin


#This script collects the name of samples from the bam files and stores them in a text file.
#March2025 AminF
#
#
#
outfile="/cfs/klemming/projects/supr/sllstore2017093/bees/amin/generode/additional/samplelist.txt"

for i in $(find /cfs/klemming/projects/supr/sllstore2017093/bees/amin/generode/results/historical/mapping/Bombus_pascuorum-GCA_905332965.1-unmasked.concat.mito.concat.hs37d5/AF*.merged.rmdup.merged.realn.bam); do
	sample=$(basename $i | cut -f1 -d.)

	echo "Processing $sample..."

	echo "$sample" >> "$outfile"
done
