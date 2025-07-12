# Load required libraries
library(dplyr)
library(ggplot2)
library(tidyr)

# Step 1: Read the CSV file
# Replace "your_file.csv" with the actual filename
df <- read.csv("F:/Bumblebee/Dardel/allidxstats.csv")

# Step 2: Check your column names
# Example expected column names (adjust these if yours differ):
# - LabID
# - Species_Nuclear
# - Species_Mito
# - Human_Nuclear
# - Human_Mito

# Step 3: Calculate total reads mapped to species and human per sample
df <- df %>%
  mutate(
    Bumblebee_Total = Bumblebee_Sum + Bumblebee_mito_Sum,
    Human_Total = Human_Sum + Human_mito_Sum,
    Total_Reads = Bumblebee_Total + Human_Total,
    Percent_Bumblebee = (Bumblebee_Total / Total_Reads) * 100,
    Percent_Human = (Human_Total / Total_Reads) * 100
  )

# Step 4: Reshape data for plotting
df_long <- df %>%
  select(LabID, Percent_Bumblebee, Percent_Human) %>%
  pivot_longer(cols = starts_with("Percent_"), names_to = "Type", values_to = "Percentage") %>%
  mutate(Type = recode(Type, "Percent_Bumblebee" = "common carder bee", "Percent_Human" = "Human"))

# Step 5: Boxplot comparison
ggplot(df_long, aes(x = Type, y = Percentage, fill = Type)) +
  geom_boxplot(alpha = 0.7, outlier.shape = NA) +
  geom_jitter(width = 0.2, alpha = 0.5) +
  labs(
   # title = "Percentage of Reads Mapped",
    x = "The reference species",
    y = "Mapped reads (%)"
  ) +
  theme_classic() +
  scale_fill_manual(values = c("common carder bee" = "#1f77b4", "Human" = "#d62728"))

ggsave("F:/Bumblebee/Plotts_thesis/idxstats.png", width = 10, height = 6)

# Step 6: Paired t-test (one-sided)
# H1: % reads mapped to species > % reads mapped to human
t_test_result <- t.test(df$Percent_Bumblebee, df$Percent_Human, 
                        paired = TRUE, alternative = "greater")

# Step 7: Print t-test results
print(t_test_result)
