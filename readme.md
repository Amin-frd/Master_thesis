# Temporal mitogenome diversity in the Swedish common carder bee (*Bombus pascuorum*)

**Amin Farhadi · MSc in Molecular Life Sciences · Stockholm University · Centre for Palaeogenetics · 2025**

A field study reported a decline in the abundance of *Bombus pascuorum* in Sweden since the 1960s. Did this decline coincide with a loss of mitochondrial genetic diversity? For my master’s thesis, I compared whole mitochondrial genomes from approximately 200 historical and contemporary specimens spanning 150 years.

## Population structure and diversity over time

I used IQ-TREE for phylogenetic analysis and PopART to visualise haplotype networks across sampling periods.

- **Population structure.** The phylogenetic trees revealed four main mitochondrial clades. The haplotype networks showed a similar pattern, consistent with the hypothesis that four subspecies occur in Sweden. Confirming their taxonomic status would require additional evidence.
- **Temporal diversity.** In some clades, historical samples contained more distinct mitochondrial haplotypes than modern samples. This suggests a possible loss of mitochondrial diversity over the study period. The number of haplotypes observed depends on sampling effort and sequence completeness, so these counts alone cannot establish a decline in population size.

## From museum specimens to sequencing libraries

Most specimens had already been sequenced. For **55 historical specimens** from the Swedish Museum of Natural History, I extracted DNA and prepared Illumina sequencing libraries in a clean room dedicated to historical and ancient DNA. I tested two ways to make museum insect processing more efficient.

| Protocol change tested | What I observed | Decision for the study |
| --- | --- | --- |
| Halve the volume of lysis buffer during DNA extraction | I detected no reduction in DNA yield under the conditions tested. | Use half the standard buffer volume. |
| Omit USER treatment during Illumina library preparation | DNA damage and sequence mismatch rates increased significantly. | Retain USER treatment in the standard protocol. |

## What this repository contains

The Bash, Python and R scripts cover sequencing quality assessment, mitochondrial alignment filtering, statistical analysis and preparation of sample metadata for haplotype networks. Individual scripts credit collaborators where applicable. The original specimen data and some collaborative analysis code are unavailable here, so the complete thesis analysis cannot be rerun from this repository alone.

## A worked example of missing data

![Six synthetic sequences with columns 3, 8 and 12 highlighted for removal and the resulting nine-base sequences](demo/alignment.svg)

The example uses **synthetic data**. Each row represents one aligned sequence. The filter removes a site from every sequence if any sample has an N or n at that site.

Look at M01 and M02. They differ at position 12, but H03 has an unknown base there. Removing the column makes M01 and M02 identical over the retained sites. This illustrates how missing data can hide real sequence differences. Comparing time periods requires attention to which sites were retained and how many samples were available in each period.

[Input FASTA](demo/input.fa) · [Missing bases by sample](demo/n_percentage.csv) · [Filtered alignment](demo/filtered.fa)

### Run the example

From the repository root in an activated Python environment, run the following commands. Tested with Python 3.12 and Biopython 1.89.

```bash
python -m pip install -r demo/requirements.txt
python demo/run.py
```

The [demo runner](demo/run.py) redirects the placeholder paths in temporary copies of the original Python scripts. It checks all six sample IDs, percentages and filtered sequences, then regenerates the CSV, FASTA and figure in the demo folder. The expected result is 9 of 12 sites retained and 3 distinct sequences. This demonstration was added after the thesis.

## Guide to the research scripts

| Research task | Starting point | What to inspect |
| --- | --- | --- |
| Assess missing sequence | [n_percentage.py](n_percentage.py) | Percentage of N bases per FASTA record |
| Prepare comparable sites | [filter_aligned_n.py](filter_aligned_n.py) | Removal of alignment columns containing N or n |
| Examine sequencing depth over time | [Historical depth](R_plotts/Depth_year_historical.R) and [depth ratio](R_plotts/depth_ratio_year.R) | Linear models using sampling year |
| Group samples by collection period | [PopART traits](R_plotts/Popart_traits_periods.R) | Matching selected sample IDs to metadata and encoding time periods |
| Examine extraction tests | [Buffer comparison](R_plotts/Buffer_test_Cq.R) | Visualisation of qPCR measurements |

The original scripts use project-specific file paths and some require cluster modules, reference contig names and indexed BAM files. Before reusing the archived depth scripts, exclude the SAMtools header from the mean. For FASTA missingness use the Python example above, since the older shell counter includes header characters.
