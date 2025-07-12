# Load required library
library(ggplot2)
library(dplyr)
library(stringr)

# Read three CSV files
#df1 <- read.csv("F:/Bumblebee/Dardel/mito_depth.csv", stringsAsFactors = FALSE)
#df2 <- read.csv("F:/Bumblebee/Dardel/Meta_data_241210.csv", stringsAsFactors = FALSE)
#df3 <- read.csv("F:/Bumblebee/Dardel/nucleus_depth.csv", stringsAsFactors = FALSE)

# Merge all three files by "LabID"
#merged_data <- df1 %>%
 # full_join(df2, by = "LabID") %>%
  #full_join(df3, by = "LabID")
data <- read.csv("F:/Bumblebee/Dardel/coverage_stats/AF_mito_vs_nuclear_coverage_modernhist.csv")
metadata <- read.csv("F:/Bumblebee/Dardel/Meta_data_241210.csv")
merged_data = merge(data,metadata, by = "LabID")

merged_data <- merged_data %>% 
  filter(Group.hist.mod. != "" & 
           !is.na(Group.hist.mod.) & 
           Group.hist.mod. == "Historical" &
           !is.na(depth_mito) & 
           !is.na(depth_nuc) & 
           depth_nuc != 0)  # Select only historical samples and Avoid division by zero

# Compute the ratio
merged_data <- merged_data %>%
  mutate(mito_nucleus_depth_ratio = depth_mito / depth_nuc)

merged_data <- merged_data %>%
  mutate(Sample_Group = case_when(str_detect(LabID, "AF") ~ "Historical (extracted by A. Farhadi)",
    TRUE ~ "Historical (extracted previously at CPG)"
  )) %>%
  mutate(Sample_Group = factor(Sample_Group, levels = c(
    "Historical (extracted previously at CPG)",
    "Historical (extracted by A. Farhadi)"
  ))) %>%
  arrange(Sample_Group)

#The line
lmdep <- lm(mito_nucleus_depth_ratio ~ Sampling_Year, data = merged_data)  # Linear model
pred_dep <- as.data.frame(predict(lmdep, interval = "confidence"))
pred_dep$Sampling_Year <- merged_data$Sampling_Year

# Create the dot plot
ggplot(merged_data, aes(x = Sampling_Year , y = mito_nucleus_depth_ratio, color = Sample_Group)) +
  geom_point(size = 4) +
  scale_x_continuous(breaks = c(1850, 1875, 1900, 1925, 1950, 1975, 2000, 2025), limits = c(1850, 2025)) +
 #scale_shape_manual(values = c(21, 22)) +
  scale_color_manual(values = c("Historical (extracted by A. Farhadi)" = "blue", 
                                "Historical (extracted previously at CPG)" = "red")) +
  #scale_color_brewer(palette = "Set1") +
  geom_line(data = pred_dep, aes(x = Sampling_Year, y = fit), color = "black", linewidth = 1) +
  labs(
    y = "Depth of mitogenome/Depth of nucleus",
    x = "sample age",
   # shape = "Sex"
  ) +
  ylim(0,125) + 
 # xlim(1860,2010)
  theme_classic() +
  theme(legend.position="none") +
  #theme(legend.title = "Colors") +
  scale_fill_discrete(name = "Colors")
# Save the plot (optional)
ggsave("F:/Bumblebee/Plotts_thesis/mito_nucleus_hist_ratio.png", width = 10, height = 6)

