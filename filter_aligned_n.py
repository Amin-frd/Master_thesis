#!/usr/bin/env python3
#this script removes the blocks of sequencing codes where there is at least one N in the alignment. The output is used for haplotype network analysis in TempNet.
from Bio import AlignIO
from Bio.Align import MultipleSeqAlignment
from Bio.SeqRecord import SeqRecord
from Bio.Seq import Seq

# Load the aligned FASTA file
alignment = AlignIO.read("/path/to/the/files/FASTA_file.aln_mafft.fa", "fasta")

# Transpose alignment (columns become rows)
columns = list(zip(*[list(record.seq) for record in alignment]))

# Filter columns that don't contain 'N' or 'n'
filtered_columns = [col for col in columns if 'N' not in col and 'n' not in col]

# Transpose back to sequences
filtered_seqs = zip(*filtered_columns)

# Create new SeqRecords
new_records = []
for i, seq in enumerate(filtered_seqs):
    new_seq = Seq(''.join(seq))
    new_record = SeqRecord(new_seq, id=alignment[i].id, description="")
    new_records.append(new_record)

# Write to output FASTA
with open("/path/to/the/files/FASTA_file_Nless.aln_mafft.fa", "w") as output_handle:
    AlignIO.write(MultipleSeqAlignment(new_records), output_handle, "fasta")

