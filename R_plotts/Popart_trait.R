# Load required libraries
library(dplyr)
library(readr)
library(tidyr)

# === INPUT FILES ===
metadata_path <- "F:/Bumblebee/Dardel/Meta_data_241210.csv"
chosen_samples_path <- "F:/Bumblebee/Dardel/FASTA/mito_minrl28_mindepth3_final/filtered5/Samplelist_mindepth3_filtered5_final.csv"

# === COLUMN NAMES ===
sample_col <- "LabID"       # Sample ID column in both files
province_col <- "Province"  # Province column in metadata

# === READ DATA ===
metadata <- read_csv(metadata_path)
chosen_samples <- read_csv(chosen_samples_path)

# === DEFINE PROVINCE TO REGION MAPPING ===
province_to_region <- c(
  "Skåne" = "Götaland",
  "Belkinge" = "Götalandt",
  "Halland" = "Götaland",
  "Småland" = "Götaland",
  "Östergötland" = "Götaland",
  "Västergötland" = "Götaland",
  "Bohuslän" = "Götaland",
  "Dalsland" = "Götaland",
  "Öland" = "Öland",
  "Gotland" = "Gotland",
  "Södermanland" = "Svealand",
  "Uppland" = "Svealand",
  "Västmanland" = "Svealand",
  "Värmland" = "Svealand",
  "Dalarna" = "Svealand",
  "Närke" = "Svealand",
  "Lappland" = "Northern Lappland",
  "Norrbotten" = "Norrland",
  "Västerbotten" = "Norrland",
  "Ångermanland" = "Norrland",
  "Medelpad" = "Norrland",
  "Jämtland" = "Norrland",
  "Härjedalen" = "Norrland",
  "Hälsingland" = "Norrland",
  "Gästrikland" = "Norrland"
)

# === FILTER TO CHOSEN SAMPLES AND MAP TO REGIONS ===
filtered_data <- metadata %>%
  filter(.data[[sample_col]] %in% chosen_samples[[sample_col]]) %>%
  mutate(Region = province_to_region[.data[[province_col]]])

# === ONE-HOT ENCODE REGIONS ===
trait_matrix <- filtered_data %>%
  select(all_of(sample_col), Region) %>%
  mutate(value = 1) %>%
  pivot_wider(names_from = Region, values_from = value, values_fill = 0)

# === FORMAT FOR POPART: HEADER + TRAIT MATRIX ===
region_cols <- colnames(trait_matrix)[-1]  # exclude sample column
header_row <- c("", region_cols)

#converting trait_matrix to all character to match the heder row
trait_matrix_chr <- trait_matrix %>%
  mutate(across(everything(), as.character))
# create header as data frame with matching column names
header_df <- setNames(as.data.frame(t(header_row)), names(trait_matrix_chr))
#Binging the header with the data
trait_output <- bind_rows(header_df, trait_matrix_chr)


# === EXPORT TO CSV ===
write_csv(trait_output, "F:/Bumblebee/Dardel/FASTA/mito_minrl28_mindepth3_final/filtered5/popart_traits_regions.csv", col_names = FALSE)

