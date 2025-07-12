# Load required library
library(ggplot2)
library(dplyr)
library(ggbreak)

# Read three CSV files
data <- read.csv("F:/Bumblebee/Dardel/coverage_stats/AF_mito_vs_nuclear_coverage_modernhist.csv")
metadata <- read.csv("F:/Bumblebee/Dardel/Meta_data_241210.csv")
merged_data = merge(data,metadata)

merged_data <- merged_data %>% filter(Group.hist.mod. != "" & !is.na(Group.hist.mod.))

merged_data <- merged_data %>%
  mutate(Sample_Group =
           case_when(
             Group.hist.mod. == "Historical" & str_detect(LabID, "AF") ~ "Historical (extracted by A. Farhadi)",
            Group.hist.mod. == "Historical" ~ "Historical (extracted previously at CPG)",
             TRUE ~ "Modern"
               )) %>%
  mutate(Sample_Group = factor(Sample_Group, levels = c(
    "Modern",
    "Historical (extracted previously at CPG)",
    "Historical (extracted by A. Farhadi)"
    
  ))) %>%
  arrange(Sample_Group)



lmcov <- lm(depth_nuc ~ depth_mito, data = merged_data)  # Linear model
pred_cov <- as.data.frame(predict(lmcov, interval = "confidence"))
pred_cov$depth_mito <- merged_data$depth_mito


# Create the dot plot
ggplot(merged_data, aes(x = depth_mito, y = depth_nuc)) +
  geom_point(aes( color = Sample_Group), size = 4) +
  scale_y_break(c(25, 70)) +
  #scale_x_break(c(1100, 3000)) +
  scale_color_manual(values = c("Historical (extracted by A. Farhadi)" = "blue", 
                                "Historical (extracted previously at CPG)" = "red",
                               "Modern" = "green")) +
  geom_line(data = pred_cov, aes(x = depth_mito, y = fit), color = "black", linewidth = 1) +
  labs(
    y = "The average depth of nucleus",
    x = "The average depth of mitogenome",
    #color = "Sample Type",
    #shape = "Sex"
  ) +
  ylim(0,100) +
  xlim(0,3100) +
  theme_classic() 
 # theme(legend.position = "none")
# Save the plot (optional)
ggsave("F:/Bumblebee/Plotts_thesis/nucleus_to_mito_broke.png", width = 10, height = 8)
