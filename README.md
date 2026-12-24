# E-Commerce Sales & Profitability Analysis

**Level:** Intermediate  
**Business domain:** Fictional German e-commerce retailer  
**Tools:** Excel, PostgreSQL, Python, Tableau Public, Statistics

## Project objective
Analyze sales, profitability, customers, products, regions, discounts, shipping and returns. Translate findings into business recommendations.

## Dataset
All data in `01_data/` is synthetically generated for this portfolio exercise. No real personal information is included.
- `orders.csv`: 5,780 order-line records
- `customers.csv`: 1,200 customers
- `products.csv`: 90 products
- `returns.csv`: 208 returned orders
- `regions.csv`: state-to-region mapping

## Key metrics (generated dataset)
- Gross sales: €258,674.28
- Net sales: €241,840.48
- Net profit: €22,944.90
- Net profit margin: 9.5%
- Orders: 3,200
- Customers: 1,108
- Return rate: 6.5%

## Folder guide
- `01_data/`: source CSVs
- `02_excel/`: workbook with source tables, KPI summary and data dictionary
- `03_sql/`: PostgreSQL schema and 27 analytical queries
- `04_python/`: Jupyter notebook and starter script
- `05_tableau/`: dashboard layout reference and build guide
- `06_report/`: executive report PDF
- `07_documentation/`: project brief and metric definitions

## Suggested study order
1. Read the project brief and data dictionary.
2. Inspect CSVs and Excel workbook.
3. Run SQL schema and import tables into PostgreSQL.
4. Work through SQL queries one by one.
5. Open the notebook and execute cells from top to bottom.
6. Rebuild the Tableau dashboard using the guide and reference image.
7. Write your own business recommendations based on the analysis.

## Important metric definitions
- Gross Sales: sum of `Sales_EUR`, before returns.
- Net Sales: sum of `Net_Sales_EUR`, returned orders excluded.
- Net Profit: sum of `Net_Profit_EUR`, returned orders charged product and shipping costs.
- Net Profit Margin: Net Profit / Net Sales.
- Return Rate: distinct returned orders / distinct orders.

## Data Ethics & Transparency

- All datasets used in this project are synthetically generated for educational and portfolio demonstration purposes.
- The fictional business and reported financial results do not represent any real company.
- All analytical findings and recommendations are based on the provided synthetic dataset.
- SQL queries, Python scripts, calculations and visualizations are documented to support reproducibility and transparency.
- The project author is responsible for understanding and explaining the analytical methods, assumptions and limitations presented in this repository.