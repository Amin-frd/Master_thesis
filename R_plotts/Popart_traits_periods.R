# === LOAD LIBRARIES ===
library(dplyr)
library(readr)
library(tidyr)

# === INPUT FILES ===
metadata_path <- "F:/Bumblebee/Dardel/Meta_data_241210.csv"
chosen_samples_path <- "F:/Bumblebee/Dardel/FASTA/mito_minrl28_mindepth3_final/filtered5/Samplelist_mindepth3_filtered5_final.csv"

# === COLUMN NAMES ===
sample_col <- "LabID"
year_col <- "Sampling_Year"

# === READ DATA ===
metadata <- read_csv(metadata_path)
chosen_samples <- read_csv(chosen_samples_path)

# === DEFINE TIME PERIOD BREAKS ===
breaks <- c(1870, 1945, 1975, 2006, Inf)
labels <- c("Historical 1870-19944", "Historical 1945-1974", "Historical 1975-2005", "Modern")

# === FILTER TO CHOSEN SAMPLES AND ASSIGN PERIOD ===
filtered_data <- metadata %>%
  filter(.data[[sample_col]] %in% chosen_samples[[sample_col]]) %>%
  mutate(
    Period = cut(.data[[year_col]], breaks = breaks, labels = labels, right = FALSE)
  )

# === ONE-HOT ENCODE TIME PERIODS ===
trait_matrix <- filtered_data %>%
  select(all_of(sample_col), Period) %>%
  mutate(value = 1) %>%
  pivot_wider(names_from = Period, values_from = value, values_fill = 0)

# === FORMAT FOR POPART: HEADER + TRAIT MATRIX ===
period_cols <- colnames(trait_matrix)[-1]
header_row <- c("", period_cols)

# Convert all columns to character for consistent binding
trait_matrix_chr <- trait_matrix %>% mutate(across(everything(), as.character))
header_df <- setNames(as.data.frame(t(header_row)), names(trait_matrix_chr))

# Combine header and trait data
trait_output <- bind_rows(header_df, trait_matrix_chr)

# === EXPORT TO CSV OR TXT ===
write_csv(trait_output, "F:/Bumblebee/Dardel/FASTA/mito_minrl28_mindepth3_final/filtered5/popart_traits_periods.csv", col_names = FALSE)
