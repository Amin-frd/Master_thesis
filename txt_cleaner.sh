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


for i in $(find /path/to/the/files); do
	sample=$(basename $i | cut -f1 -d.)

	echo "Processing $sample..."

	vim -c 'v/^\(chr_\|HG\)/d' -c 'wq' "$i"
done
