library(dplyr)

#load the csv file

df <- read.csv("/path/to/files/Meta_data_241210.csv")

# load the csv file with list of the samples that you need

chosen <- read.csv("/path/to/files/Samplelist_mindepth3_filtered5_final.csv")

# Define the columns of the file

sample_col <- "LabID"
year_col <- "Sampling_Year"

# Define the breaks in periods and their labels

breaks <- c(1870, 1945, 1975, 2006, Inf)
labels <- c(1, 2, 3, 4)

#Assign periods

df$period <- cut(df[[year_col]], breaks = breaks, labels = labels, right = FALSE)

# filter the samples to only have the necessary samples
filtered_df <- df %>%
  filter(.data[[sample_col]] %in% chosen[[samp]])

#Create he output
result_df <- df %>% select(all_of(sample_col), period)

#Export the result

write.csv(result_df, "/path/to/files/Period_codes_tempnet_mindepth3_filtered5_final.csv", row.names = FALSE)
