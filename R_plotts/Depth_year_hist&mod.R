# Load required library
library(ggplot2)
library(dplyr)
library(stringr)
# Read three CSV files
df1 <- read.csv("F:/Bumblebee/Dardel/coverage_stats/AF_mito_vs_nuclear_coverage_modernhist.csv", stringsAsFactors = FALSE)
df2 <- read.csv("F:/Bumblebee/Dardel/Meta_data_241210.csv", stringsAsFactors = FALSE)


# Merge all three files by "LabID"
merged_data <- df1 %>%
  full_join(df2, by = "LabID")


merged_data <- merged_data %>% filter(Group.hist.mod. != "" & !is.na(Group.hist.mod.))

#categorize the historical data
merged_data <- merged_data %>%
  mutate(Sample_Group =
           case_when(
             Group.hist.mod. == "Historical" & str_detect(LabID, "AF") ~ "The new historical samples",
             Group.hist.mod. == "Historical" ~ "The old historical samples",
             TRUE ~ "Modern"
           )) %>%
  arrange(Sample_Group)


# Create the dot plot
ggplot(merged_data, aes(x =Sampling_Year , y = depth_mito)) +
  geom_point(aes( color = Sample_Group),size = 4) +
  scale_color_manual(values =c("The new historical samples" = "darkorange2", 
                               "The old historical samples" = "orange",
                               "Modern" = "darkblue")) +
  scale_x_continuous(breaks = c(1850, 1875, 1900, 1925, 1950, 1975, 2000, 2025), limits = c(1850, 2025)) +

  labs(
    y = "The depth of mitogenome (X)",
    x = "Year of sampling",
    color = "Sample Type",
    #shape = "Sex"
  ) +
  ylim(0, 1100) +
  #xlim(1860, 2030)
theme_classic() +
  theme(legend.position = "none")
# Save the plot (optional)
ggsave("F:/Bumblebee/Plotts_thesis/Depth_year_hist&mod_zoomed.png", width = 16, height = 9)
