#!/bin/bash -l
module load bioinfo-tools cray-R PDC/23.12 R/4.4.1-cpeGNU-23.12
echo "LabID,Bumblebee_Sum,Human_Sum,Bumblebee_mito_Sum,Human_mito_Sum,Bumblebee_Proportion,Human_Proportion,Bumblebee_mito_Proportion,Human_mito_Proportion">stats/allidxstats_new.csv
for file in $(find /path/to/the/files/outputs/idxstats_alloutput/*)
#for file in $(find /path/to/the/files/archive/idxstats_modern_outputs/*)
do id=$(basename $file | cut -f1 -d".")
	Rscript stats/idxstats.R $file $id >> /path/to/the/files/stats/allidxstats_new.csv
done
