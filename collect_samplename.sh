!/bash/bin


#This script collects the name of samples from the bam files and stores them in a text file.
#March2025 AminF
#
#
#
outfile="/path/to/the/files/samplelist.txt"

for i in $(find /path/to/the/files/AF*.merged.rmdup.merged.realn.bam); do
	sample=$(basename $i | cut -f1 -d.)

	echo "Processing $sample..."

	echo "$sample" >> "$outfile"
done
