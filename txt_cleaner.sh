#!/bin/bash
#
#
#
#
#
#
#
#
#
#
#This script removes all the lines in the specified text file that do not contain "chr" or "HG"
#
#


for i in $(find /cfs/klemming/projects/supr/sllstore2017093/bees/amin/generode/outputs/Bee_chr/*); do
	sample=$(basename $i | cut -f1 -d.)

	echo "Processing $sample..."

	vim -c 'v/^\(chr_\|HG\)/d' -c 'wq' "$i"
done
