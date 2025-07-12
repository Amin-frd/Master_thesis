#!/usr/bin/env python3

from Bio import AlignIO
from Bio.Align import MultipleSeqAlignment
from Bio.SeqRecord import SeqRecord
from Bio.Seq import Seq

# Load the aligned FASTA file
alignment = AlignIO.read("/cfs/klemming/projects/supr/sllstore2017093/bees/amin/generode/outputs/mito_minrl28_Mindepth5/filtered5/Bpascuorum_mito_filtered5_minrl28_fasta2_mindepth5.mq25.bq30.removed2547to10003.aln_mafft.fa", "fasta")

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
with open("/cfs/klemming/projects/supr/sllstore2017093/bees/amin/generode/outputs/mito_minrl28_Mindepth5/filtered5/Bpascuorum_mito_Nless_filtered5_minrl28_fasta2_mindepth5.mq25.bq30.removed2547to10003.aln_mafft.fa", "w") as output_handle:
    AlignIO.write(MultipleSeqAlignment(new_records), output_handle, "fasta")

