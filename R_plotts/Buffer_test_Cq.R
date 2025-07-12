library(ggplot2)
library(dplyr)

#load the data from a csv file
data <- read.csv("F:/Bumblebee/Dardel/ACAB_test/Buffer_test_Cq.csv")

#change treatment names
cq <- data %>%
  mutate(Treatment = recode(Treatment,
                            `1` = "Full MAGIC Buffer",
                            `2` = "Half MAGIC Buffer",
                            `3` = "The negative control"))
# Separate negative controls from the rest
neg_controls <- cq %>% filter(Treatment == "The negative control")
main_data <- cq %>% filter(Treatment != "The negative control")

# Plot
ggplot() +
  # Background rectangles
  #annotate("rect", xmin = 0.5, xmax = 3.5, ymin = 0, ymax = 20, alpha = 0.3, fill = "orange") +
  #annotate("rect", xmin = 3.5, xmax = 6.5, ymin = 0, ymax = 20, alpha = 0.3, fill = "yellow") +
  #annotate("rect", xmin = 6.5, xmax = 7.5, ymin = 0, ymax = 20, alpha = 0.3, fill = "orange") +
  #annotate("rect", xmin = 7.5, xmax = 8.5, ymin = 0, ymax = 20, alpha = 0.3, fill = "yellow") +
  # Main bars (Full and Half MAGIC Buffer)
  geom_bar(data = main_data, 
           aes(x = LabID, y = mean_Cq, fill = Treatment), 
           stat = "identity", position = position_dodge(width = 0.9), 
           width = 0.8, color = "black") +
  
  # Negative controls: thinner, stacked together
  geom_bar(data = neg_controls,
           aes(x = LabID, y = mean_Cq, fill = Treatment), 
           stat = "identity", width = 0.4, color = "black") +
  
  # Fill color scale for main data
  scale_fill_manual(values = c("Full MAGIC Buffer" = "darkblue", 
                               "Half MAGIC Buffer" = "turquoise1",
                               "The negative control" = "gray")) +
  #Add a dashed line to separate the batches
  geom_vline(xintercept = c(3.5,6.5), linetype="dashed") +
  
  annotate(geom = "text", x = 2 , y = 20 , label= "Batch 1", color= "black") +
  annotate(geom = "text", x = 5 , y = 20 , label= "Batch 2", color= "black") +
  
  labs(x = "Sample ID", y = "Number of qPCR cycles") +
  theme_classic() +
  theme(legend.justification = c("right", "bottom")) +
  ylim(0, 20)

ggsave("F:/Bumblebee/Plotts_thesis/Cq_comparisson_buffer_test.png", height = 6, width = 10)
