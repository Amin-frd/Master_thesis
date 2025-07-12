#install.packages("htmlwidgets")

library(Biostrings)
library(dplyr)
library(plotly)
library(htmlwidgets)

# Define the folder containing FASTA files
folder_path <- "F:/Bumblebee/Dardel/FASTA/mito_minrl28_mindepth3_final/The_unprocessed_fasta"

#Define the output file
output_folder <- "F:/Bumblebee/Plotts_thesis"

# Function to process all FASTA files and count covered reads per site
process_all_fastas <- function(folder_path) {
  fasta_files <- list.files(path = folder_path, pattern = "*.fa", full.names = TRUE)
  
  # Check if there are any files
  if (length(fasta_files) == 0) {
    stop("No FASTA files found in the specified folder.")
  }
  
  # Read all sequences from all FASTA files
  all_sequences <- DNAStringSet()
  for (fasta_file in fasta_files) {
    seq_data <- readDNAStringSet(fasta_file)
    all_sequences <- c(all_sequences, seq_data)  # Combine all sequences
  }
  
  # Get sequence length (assuming all sequences have the same length)
  seq_length <- nchar(all_sequences[1])
  covered_reads <- rep(0, seq_length)  # Initialize vector to count valid bases per position
  
  # Loop through each sequence and count how many have a valid base (A, T, C, G) at each position
  for (i in 1:length(all_sequences)) {
    seq_char <- as.character(all_sequences[i])
    covered_reads <- covered_reads + (strsplit(seq_char, NULL)[[1]] != "N")  # Count valid bases
  }
  
  # Create a data frame for plotting
  coverage_data <- data.frame(position = 1:seq_length, Covered_Reads = covered_reads)
  
  # Generate the interactive plot
  plot <- plot_ly(data = coverage_data, x = ~position, y = ~covered_reads, type = "scatter", mode = "lines",
                  line = list(color = "red", width = 2))%>%
    layout(
           xaxis = list(title = 'Position'),
           yaxis = list(title = 'Number of Covered Reads'),
           shapes = list(
             list(
               type = "rect",
               layer = "below",
               x0 = 2547, x1 = 10003,
               y0 = 0, y1 = 220,
               xref = "x",
               yref = "y",
               fillcolor = "blue",
               line = list(width = 0),
               opacity = 0.3

             )
           )
    )
  
  # Define output filenames
  png_file <- paste0(output_folder, "/Covered_Reads_final_Plot.png")
  pdf_file <- paste0(output_folder, "/Covered_Reads_final_Plot.pdf")
  html_file <- paste0(output_folder, "/Covered_Reads_final_Plot.html")
  
  # Save as PNG
  plotly::save_image(plot, file = png_file)
  
  # Save as PDF
  plotly::save_image(plot, file = pdf_file)
  
  # Save as HTML
  htmlwidgets::saveWidget(plot, file = html_file)
  
  return(paste("Plots saved as:", png_file, pdf_file, html_file))
}


# Run the function
message(process_all_fastas(folder_path))

