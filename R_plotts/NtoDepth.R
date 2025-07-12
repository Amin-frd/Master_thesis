# Load required library
library(ggplot2)
library(dplyr)

# Read three CSV files
df1 <- read.csv("F:/Bumblebee/Dardel/coverage_stats/AF_mito_vs_nuclear_coverage_modernhist.csv", stringsAsFactors = FALSE)
df2 <- read.csv("F:/Bumblebee/Dardel/Meta_data_241210.csv", stringsAsFactors = FALSE)
df3 <- read.csv("F:/Bumblebee/Dardel/FASTA/mito_minrl28_Mindepth3/n_percentage_minrl28_Mindepth3_removed2547to10003.csv", stringsAsFactors = FALSE)

# Merge all three files by "LabID"
merged_data <- df1 %>%
  full_join(df2, by = "LabID") %>%
  full_join(df3, by = "LabID")

merged_data <- merged_data %>% filter(Group.hist.mod. != "" & !is.na(Group.hist.mod.))


# View merged data
print(head(merged_data))


# Create the dot plot
ggplot(merged_data, aes(x = depth_mito, y = N_Percentage)) +
  geom_point(aes(color = Group.hist.mod.), size = 4) +
  #scale_shape_manual(values = c(21, 22)) +
  scale_color_manual(values = c("orange", "darkblue")) +
  labs(
    title = "The percentage of ambiguity to the average depth of mitogenome (min depth 3)",
    y = "N sites (%)",
    x = "Depth of mitogenome (X)",
    #color = "Sample Type",
    shape = "Sex"
  ) +
  ylim(0,100) +
  #xlim(0, 3100) +
  #xlim(0,100)
  xlim(0,450)
  #xlim(0, 50)
theme_gray()
# Save the plot (optional)
ggsave("F:/Bumblebee/Plotts_thesis/stats/N_to_Depth_mindepth3_zoom.png", width = 8, height = 6)
