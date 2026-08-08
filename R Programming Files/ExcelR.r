# Load required libraries
library(readxl)
library(writexl)
library(dplyr)
library(ggplot2)
library(ggcorrplot)

# Helper function to calculate mode
get_mode <- function(v) {
  uniqv <- unique(v)
  uniqv[which.max(tabulate(match(v, uniqv)))]
}

process_airbnb_data <- function(input_file, output_file) {
  message("Loading dataset...")
  df <- read_excel(input_file, sheet = "ListingData")
  message("Initial row count: ", nrow(df))
  
  # 1. Remove duplicate entries
  df <- df %>% distinct()
  message("Row count after removing duplicates: ", nrow(df))
  
  # 2. Standardize "Private room" to "Private Room"
  if ("room_type" %in% colnames(df)) {
    df$room_type <- ifelse(df$room_type == "Private room", "Private Room", df$room_type)
  }
  
  # 3. Fill missing values using MEDIAN
  price_median <- median(df$price, na.rm = TRUE)
  avail_median <- median(df$availability_365, na.rm = TRUE)
  
  df$price[is.na(df$price)] <- price_median
  df$availability_365[is.na(df$availability_365)] <- avail_median
  message("Filled missing values with medians.")
  
  # 4. Remove outliers using IQR method on price
  Q1 <- quantile(df$price, 0.25, na.rm = TRUE)
  Q3 <- quantile(df$price, 0.75, na.rm = TRUE)
  IQR_val <- Q3 - Q1
  lower_bound <- Q1 - 1.5 * IQR_val
  upper_bound <- Q3 + 1.5 * IQR_val
  
  df_cleaned <- df %>% filter(price >= lower_bound & price <= upper_bound)
  message("Row count after removing price outliers (IQR): ", nrow(df_cleaned))
  
  # 5. Save cleaned dataframe to Excel
  write_xlsx(df_cleaned, output_file)
  message("Saved cleaned dataset to: ", output_file, "\n")
  
  # 6. Print Summary Statistics
  cat("========================================\n")
  cat("         SUMMARY STATISTICS (R)         \n")
  cat("========================================\n")
  cat("Total count of listings:          ", nrow(df_cleaned), "\n")
  cat("Minimum price:                    $", sprintf("%.2f", min(df_cleaned$price)), "\n")
  cat("Maximum price:                    $", sprintf("%.2f", max(df_cleaned$price)), "\n")
  cat("Mean price of listings:           $", sprintf("%.2f", mean(df_cleaned$price)), "\n")
  cat("Median of number_of_reviews:      ", median(df_cleaned$number_of_reviews), "\n")
  cat("Mode of minimum_nights:           ", get_mode(df_cleaned$minimum_nights), "\n")
  cat("Standard Deviation of price:      $", sprintf("%.2f", sd(df_cleaned$price)), "\n")
  cat("Correlation (price & availability):", sprintf("%.4f", cor(df_cleaned$price, df_cleaned$availability_365)), "\n")
  cat("========================================\n")
  
  # 7. Generate and save Plots
  
  # Plot 1: Histogram of number_of_reviews
  p1 <- ggplot(df_cleaned, aes(x = number_of_reviews)) +
    geom_histogram(bins = 30, fill = "#3498db", color = "black") +
    theme_minimal() +
    labs(title = "Histogram of Number of Reviews", x = "Number of Reviews", y = "Frequency")
  ggsave("histogram_number_of_reviews_R.png", p1, width = 8, height = 5)
  
  # Plot 2: Bar Chart of minimum_nights (Top 10 most frequent)
  top_min_nights <- df_cleaned %>%
    count(minimum_nights) %>%
    top_n(10, n) %>%
    arrange(minimum_nights)
  
  p2 <- ggplot(top_min_nights, aes(x = factor(minimum_nights), y = n)) +
    geom_bar(stat = "identity", fill = "#e67e22", color = "black") +
    theme_minimal() +
    labs(title = "Bar Chart of Minimum Nights", x = "Minimum Nights", y = "Count of Listings")
  ggsave("barchart_minimum_nights_R.png", p2, width = 9, height = 5)
  
  # Plot 3: Scatter Plot of availability_365 vs price
  p3 <- ggplot(df_cleaned, aes(x = availability_365, y = price)) +
    geom_point(alpha = 0.5, color = "#2ecc71") +
    geom_smooth(method = "lm", se = FALSE, color = "darkgreen") +
    theme_minimal() +
    labs(title = "Scatter Plot of Availability 365 vs Price", x = "Availability 365 (Days)", y = "Price ($)")
  ggsave("scatterplot_availability_365_R.png", p3, width = 8, height = 5)
  
  # Plot 4: Heatmap of Correlations
  corr_vars <- df_cleaned %>% select(price, minimum_nights, number_of_reviews, availability_365)
  corr_matrix <- cor(corr_vars)
  
  p4 <- ggcorrplot(corr_matrix, lab = TRUE, lab_size = 4, method = "square", 
                   colors = c("#6D9EC1", "white", "#E46726"), title = "Heatmap of Correlations")
  ggsave("correlation_heatmap_R.png", p4, width = 7, height = 5)
  
  message("\nAll charts saved successfully!")
}

# Run execution
input_file <- "AirBnBSummary_v2 (1).xlsx"
output_file <- "AirBnBSummary_v2_R_Cleaned.xlsx"
process_airbnb_data(input_file, output_file)