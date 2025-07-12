#!/usr/bin/env python3
import csv
from Bio import SeqIO

# Input and output file names
fasta_file = "/cfs/klemming/projects/supr/sllstore2017093/bees/amin/generode/outputs/mito_minrl28_Mindepth5/Bpascuorum_mito_minrl28_fasta2_mindepth5.mq25.bq30.removed2547to10003.fa"
output_csv = "/cfs/klemming/projects/supr/sllstore2017093/bees/amin/generode/outputs/mito_minrl28_Mindepth5/n_percentage_minrl28_Mindepth5.csv"

results = []

# Read FASTA and compute N percentage
with open(fasta_file, "r") as fasta:
    for record in SeqIO.parse(fasta, "fasta"):
        sample_id = record.id  # Extract sample ID from header
        sequence = str(record.seq)

        total_length = len(sequence)
        n_count = sequence.upper().count("N")
        n_percentage = (n_count / total_length) * 100 if total_length > 0 else 0

        results.append([sample_id, round(n_percentage, 2)])

# Write results to CSV
with open(output_csv, "w", newline="") as csvfile:
    writer = csv.writer(csvfile)
    writer.writerow(["Sample_ID", "N_Percentage"])
    writer.writerows(results)

print(f"Results saved in {output_csv}")

