# Load required library
library(ggplot2)
library(dplyr)
library(stringr)
# Read three CSV files
#df1 <- read.csv("F:/Bumblebee/Dardel/coverage_stats/AF_mito_vs_nuclear_coverage_modernhist.csv", stringsAsFactors = FALSE)
#df2 <- read.csv("F:/Bumblebee/Dardel/Meta_data_241210.csv", stringsAsFactors = FALSE)


# Merge all three files by "LabID"
#merged_data <- df1 %>%
#  full_join(df2, by = "LabID")


#merged_data <- merged_data %>% filter(Group.hist.mod. != "" & !is.na(Group.hist.mod.) & Group.hist.mod. == "Historical")

#categorize the historical data
#merged_data <- merged_data %>%
#  mutate(Sample_Group =
#           case_when(
#             Group.hist.mod. == "Historical" & str_detect(LabID, "AF") ~ "The new historical samples",
#             Group.hist.mod. == "Historical" ~ "The old historical samples",
#             TRUE ~ "Modern"
#           )) %>%
#  arrange(Sample_Group)

#The line
#lmdep <- lm(depth_mito ~ Sampling_Year, data = merged_data)  # Linear model
#pred_dep <- as.data.frame(predict(lmdep, interval = "confidence"))
#pred_dep$Sampling_Year <- merged_data$Sampling_Year

df1 <-read.csv("F:/Bumblebee/Dardel/coverage_stats/AF_mito_vs_nuclear_coverage_modernhist.csv", sep = ",")
df2 <- read.csv("F:/Bumblebee/Dardel/Meta_data_241210.csv", sep = ",")

merged_data=merge(df1,df2, by="LabID")

merged_data <- merged_data %>% filter(Group.hist.mod. != "" & !is.na(Group.hist.mod.)) %>%
  filter(Group.hist.mod.=="Historical")


merged_data <- merged_data %>%
  mutate(Sample_Group = case_when(str_detect(LabID, "AF") ~ "Historical (extracted by A. Farhadi)",
                                  TRUE ~ "Historical (extracted previously at CPG)"
  )) %>%
  mutate(Sample_Group = factor(Sample_Group, levels = c(
    "Historical (extracted previously at CPG)",
    "Historical (extracted by A. Farhadi)"
  ))) %>%
  arrange(Sample_Group)

lmmd <- lm(depth_mito ~ Sampling_Year, data = merged_data)  # Linear model
pred_md <- as.data.frame(predict(lmmd, interval = "confidence"))
pred_md$Sampling_Year <- merged_data$Sampling_Year
r2md <- summary(lmmd)$r.squared
pvalmd <- summary(lmmd)$coefficients[2, 4]

# Create the dot plot
#    ggplot(merged_data, aes(x =Sampling_Year , y = depth_mito)) +
#  geom_point(aes( color = Sample_Group),size = 4) +
#  scale_color_manual(values =c("The new historical samples" = "darkorange2", 
#                               "The old historical samples" = "orange",
#                               "Modern" = "darkblue")) +
#  geom_line(data = pred_dep, aes(x = Sampling_Year, y = fit), color = "black", linewidth = 1) +
#  scale_x_continuous(breaks = c(1850, 1875, 1900, 1925, 1950, 1975, 2000, 2025), limits = c(1850, 2025)) +
  
#  labs(
#    y = "The depth of mitogenome (X)",
#    x = "Year of sampling",
#    color = "Sample Type",
    #shape = "Sex"
#  ) +
#  ylim(0, 300) +
  #xlim(1860, 2030)
#  theme_classic() +
#  theme(legend.position = "none")
 ggplot(merged_data, aes(x=Sampling_Year)) +
  geom_point(aes( y=depth_mito, color=Sample_Group), size=5) +
  scale_color_manual(values = c("Historical (extracted by A. Farhadi)" = "blue", 
                                "Historical (extracted previously at CPG)" = "red")) +
  #scale_color_brewer(palette = "Set1") +
  geom_line(data = pred_md, aes(x = Sampling_Year, y = fit), color = "black", linewidth = 1) +
  scale_x_continuous(breaks = c(1850, 1875, 1900, 1925, 1950, 1975, 2000, 2025), limits = c(1850, 2025)) +
  labs(y="Depth of mitogenome", x="Sample age") +
  theme_classic() +
  ylim(0,300) +
   theme(legend.position = "none")
# Save the plot (optional)
ggsave("F:/Bumblebee/Plotts_thesis/Depth_year_hist.png", width = 10, height = 6)
