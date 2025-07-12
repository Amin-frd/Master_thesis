#!/usr/bin/env Rscript
args=commandArgs(trailingOnly=TRUE)
file=args[1]
id=args[2]
#load table file
#define which chromosome are which
#add categories to table: bumblebee, human, mito
#sum the number of reads per category and total
#print them id,count_bumblebee,count_human,count_bumblebee_mito,count_human_mito,count_total 
#all the things that are counted should be (count_bumblebee/count_total)
# Function to assign groups based on patterns
library(tidyverse)
assign_group <- function(value) {
  if (grepl("^(chr_*)", value)) {
    return("Bumblebee")
  } else if (grepl("^(GL*|X|Y|1|2|3|4|5|6|7|8|9|10|11|12|13|14|15|16|17|18|19|20|21|22|NC_007605|hs37d5)", value)) {
    return("Human")
  } else if (value == "HG995285.1") {
    return("Bumblebee_mito")
  } else if (value == "MT") {
    return("Human_mito")
  } else {
    return("Other")
  }
}

# Load input data (space-separated, without headers)
data <- read.table(file)

# Assign column names (assuming there are 4 columns)
colnames(data) <- c("Reference_name", "Sequence_length", "Mapped_reads", "Unmapped_reads")

# Assign groups dynamically based on patterns
data <- data %>%
  mutate(Group = sapply(Reference_name, assign_group)) %>%
  select(Reference_name, Mapped_reads, Group)

# Convert Col2 to numeric
data <- data %>%
  mutate(Mapped_reads = as.numeric(Mapped_reads))

# Summarize data by group
group_summary <- data %>%
  group_by(Group) %>%
  summarize(
    GroupSum = sum(Mapped_reads, na.rm = TRUE),  # Sum of Col2 for each group
    Count = n()                         # Count of items in each group
  ) %>%
  ungroup()

# Calculate total count and proportions
total_count <- sum(group_summary$GroupSum, na.rm = TRUE)
group_summary <- group_summary %>%
  mutate(
    Proportion = GroupSum / total_count  # Proportion of each group
  )
print(paste0(id,",",group_summary$GroupSum[1],",",group_summary$GroupSum[3],",",group_summary$GroupSum[2],",",group_summary$GroupSum[4],",",group_summary$Proportion[1],",",group_summary$Proportion[3],",",group_summary$Proportion[2],",",group_summary$Proportion[4]))


