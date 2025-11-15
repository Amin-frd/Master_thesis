module load bioinfo-tools
module load samtools/1.20 

for i in /path/to/the/files/*.merged.rmdup.merged.realn.bam; do
	echo "Indexing $i..."
 samtools index "$i" /path/to/the/files/$(basename "$i").bai
done
