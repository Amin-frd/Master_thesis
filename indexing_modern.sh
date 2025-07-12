module load bioinfo-tools
module load samtools/1.20 

for i in /cfs/klemming/projects/supr/sllstore2017093/bees/amin/generode/results/modern/mapping/Bombus_pascuorum-GCA_905332965.1-unmasked.concat.mito.concat.hs37d5/*.merged.rmdup.merged.realn.bam; do
	echo "Indexing $i..."
 samtools index "$i" /cfs/klemming/projects/supr/sllstore2017093/bees/amin/generode/results/modern/mapping/Bombus_pascuorum-GCA_905332965.1-unmasked.concat.mito.concat.hs37d5/$(basename "$i").bai
done
