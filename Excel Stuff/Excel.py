import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns

def process_airbnb_data(input_file, output_file):
    # 1. Load the Excel file
    print("Loading dataset...")
    df = pd.read_excel(input_file, sheet_name='ListingData')
    print(f"Initial row count: {len(df)}")

    # 2. Remove duplicate entries
    df = df.drop_duplicates()
    print(f"Row count after removing duplicates: {len(df)}")
 
    # 3. Standardize "Private room" to "Private Room"
    if 'room_type' in df.columns:
        df['room_type'] = df['room_type'].replace({'Private room': 'Private Room'})
        print("Standardized room types.")

    # 4. Fill missing values using the MEDIAN function
    numeric_cols = df.select_dtypes(include=[np.number]).columns
    for col in numeric_cols:
        if df[col].isnull().sum() > 0:
            median_val = df[col].median()
            df[col] = df[col].fillna(median_val)
            print(f"Filled missing values in '{col}' with median: {median_val}")

    # 5. Remove outliers using the Interquartile Range (IQR) method on price
    Q1 = df['price'].quantile(0.25)
    Q3 = df['price'].quantile(0.75)
    IQR = Q3 - Q1
    lower_bound = Q1 - 1.5 * IQR
    upper_bound = Q3 + 1.5 * IQR

    df_cleaned = df[(df['price'] >= lower_bound) & (df['price'] <= upper_bound)].copy()
    print(f"Row count after removing price outliers (IQR): {len(df_cleaned)}")

    # 6. Save the cleaned dataframe to a new Excel file
    df_cleaned.to_excel(output_file, index=False)
    print(f"Saved cleaned data to: {output_file}\n")

    # 7. Display required statistics
    print("=" * 40)
    print("         SUMMARY STATISTICS         ")
    print("=" * 40)
    print(f"Total count of listings:          {len(df_cleaned)}")
    print(f"Minimum price:                    ${df_cleaned['price'].min():.2f}")
    print(f"Maximum price:                    ${df_cleaned['price'].max():.2f}")
    print(f"Mean price of listings:           ${df_cleaned['price'].mean():.2f}")
    print(f"Median of number_of_reviews:      {df_cleaned['number_of_reviews'].median():.1f}")
    print(f"Mode of minimum_nights:           {df_cleaned['minimum_nights'].mode()[0]}")
    print(f"Standard Deviation of price:      ${df_cleaned['price'].std():.2f}")
    
    corr_val = df_cleaned['price'].corr(df_cleaned['availability_365'])
    print(f"Correlation (price & availability): {corr_val:.4f}")
    print("=" * 40)

    # 8. Create and save visualizations
    plt.style.use('seaborn-v0_8-whitegrid')

    # Plot 1: Histogram of number_of_reviews
    plt.figure(figsize=(8, 5))
    plt.hist(df_cleaned['number_of_reviews'], bins=30, color='#3498db', edgecolor='black')
    plt.title('Histogram of Number of Reviews', fontsize=14, fontweight='bold')
    plt.xlabel('Number of Reviews')
    plt.ylabel('Frequency')
    plt.tight_layout()
    plt.savefig('histogram_number_of_reviews.png')
    plt.close()

    # Plot 2: Bar Chart of minimum_nights (Top 10 most frequent)
    plt.figure(figsize=(9, 5))
    min_nights_counts = df_cleaned['minimum_nights'].value_counts().head(10).sort_index()
    plt.bar(min_nights_counts.index.astype(str), min_nights_counts.values, color='#e67e22', edgecolor='black')
    plt.title('Bar Chart of Minimum Nights', fontsize=14, fontweight='bold')
    plt.xlabel('Minimum Nights')
    plt.ylabel('Count of Listings')
    plt.tight_layout()
    plt.savefig('barchart_minimum_nights.png')
    plt.close()

    # Plot 3: Scatter Plot of availability_365 vs price
    plt.figure(figsize=(8, 5))
    plt.scatter(df_cleaned['availability_365'], df_cleaned['price'], alpha=0.5, color='#2ecc71', edgecolors='none')
    plt.title('Scatter Plot of Availability 365 vs Price', fontsize=14, fontweight='bold')
    plt.xlabel('Availability 365 (Days)')
    plt.ylabel('Price ($)')
    plt.tight_layout()
    plt.savefig('scatterplot_availability_365.png')
    plt.close()

    # Plot 4: Heatmap of Correlations
    plt.figure(figsize=(7, 5))
    corr_cols = ['price', 'minimum_nights', 'number_of_reviews', 'availability_365']
    corr_matrix = df_cleaned[corr_cols].corr()
    sns.heatmap(corr_matrix, annot=True, cmap='Blues', fmt='.3f', linewidths=0.5, vmin=-1, vmax=1)
    plt.title('Heatmap of Correlations', fontsize=14, fontweight='bold')
    plt.tight_layout()
    plt.savefig('correlation_heatmap.png')
    plt.close()

    print("\nAll 4 chart images saved successfully to your directory!")

# Run the program
if __name__ == '__main__':
    input_filename = 'AirBnBSummary_v2 (1).xlsx'
    output_filename = 'AirBnBSummary_v2_Python_Cleaned.xlsx'
    process_airbnb_data(input_filename, output_filename)