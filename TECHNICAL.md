# Technical Documentation
## Olist Market & Logistics Intelligence

**Project Type:** End-to-End Data Analytics  
**Database:** PostgreSQL  
**Programming:** Python  
**Visualization:** Power BI  
**Dataset:** Olist Brazilian E-Commerce Public Dataset

---

# 1. Project Objective

The objective of this project was to investigate regional differences in customer spending and logistics performance between Paraíba (PB) and São Paulo (SP).

The central business question was:

> Why do customers in Paraíba (PB) spend more per order than customers in São Paulo (SP), and does higher delivery cost create a market disadvantage?

The analysis was designed to move beyond descriptive comparisons and investigate the underlying factors associated with regional differences.

The investigation covered:

- Order-level spending patterns.
- Product pricing and purchasing mix.
- Shipping distance and freight charges.
- Seller distribution and regional coverage.
- Delivery performance and customer reviews.
- Statistical validation of observed relationships.
- Potential business improvements and financial scenarios.

# 2. Technology Stack

| Technology | Application |
|---|---|
| PostgreSQL | Data storage, querying and transformation |
| SQL | Data validation, aggregation and analysis |
| Python | Statistical analysis and data processing |
| Pandas | Data manipulation and cleaning |
| NumPy | Numerical calculations |
| SciPy | Hypothesis testing |
| Statsmodels | Regression modelling and diagnostics |
| Scikit-learn | Analytical environment and supporting data science tools |
| Matplotlib | Statistical visualizations |
| Seaborn | Exploratory data visualization |
| Power BI | Interactive business intelligence dashboard |
| DAX | Measures and calculated columns |
| VS Code | Development environment |
| Jupyter Notebook | Statistical analysis |

# 3. Dataset and Data Model

The project uses the Olist Brazilian E-Commerce Public Dataset.

The dataset contains multiple related tables representing customers, orders, products, sellers, reviews and geographic information.

### Tables used

| Table | Purpose |
|---|---|
| customers | Customer location and state |
| orders | Order status and purchase/delivery timestamps |
| order_items | Product prices, freight and seller information |
| products | Product categories, weights and dimensions |
| sellers | Seller location and state |
| order_reviews | Customer review scores |
| geolocation | Geographic coordinates associated with ZIP prefixes |
| category_translation | Portuguese-to-English category mapping |

### Relational structure

The main relationships were established through primary and foreign key fields:

- customers → orders
- orders → order_items
- products → order_items
- sellers → order_items
- orders → order_reviews
- products → category_translation

Geolocation was handled separately because ZIP prefixes contain duplicate geographic records. Geographic coordinates were aggregated by ZIP prefix before joining.

### Important data considerations

Several precautions were taken to preserve analytical accuracy:

1. Order-level metrics were calculated after aggregating item-level records.
2. Review records were aggregated per order before joining to orders.
3. Duplicate order-item keys were checked.
4. Missing values were examined before statistical analysis.
5. Geolocation records were aggregated before distance calculations.
6. Delivered orders were used for customer spending and delivery-performance comparisons.

# 4. SQL Analysis

All SQL scripts are organised in the `sql/` directory.

## 4.1 Data Validation

**File:** `01_data_validation.sql`

The initial stage focused on understanding the dataset and validating its structure.

Checks included:

- Row counts across the main tables.
- Customer distribution by state.
- Order status distribution.
- Duplicate order-item identifiers.
- Missing product prices and freight values.
- Delivered order counts for PB and SP.

### Validation results

| Table | Records |
|---|---:|
| Sellers | 3,095 |
| Products | 32,951 |
| Customers | 99,441 |
| Orders | 99,441 |
| Order Reviews | 99,224 |
| Order Items | 112,650 |

No duplicate order-item keys or missing price/freight values were found in the order-items table.

Delivered order counts:

- PB: 517
- SP: 40,501

These validation checks established the foundation for subsequent analysis.

## 4.2 Customer Spending Analysis

**File:** `02_spending_analysis.sql`

The objective was to understand whether the spending difference was associated with higher product prices, larger baskets or delivery charges.

### Order-level aggregation

Order items were aggregated by `order_id` to calculate:

- Total item value per order.
- Total freight per order.
- Total customer spend per order.

The aggregated results were joined with orders and customers to compare PB and SP.

### Results

| Metric | PB | SP |
|---|---:|---:|
| Delivered Orders | 517 | 40,501 |
| Average Item Spend | R$217.77 | R$125.12 |
| Average Freight | R$48.84 | R$17.33 |
| Total Customer Spend | R$266.61 | R$142.46 |

PB customers spent approximately 87.1% more per delivered order, including freight.

### Order size investigation

Average items per order:

- PB: 1.13
- SP: 1.15

Median items per order was 1 in both states.

This indicated that larger order quantities were not a convincing explanation for PB's higher average order value.

### Category-level investigation

Category-level comparisons were performed to understand whether differences in product categories and prices contributed to the spending gap.

Examples:

| Category | PB Average Item Price | SP Average Item Price |
|---|---:|---:|
| Health & Beauty | R$206.47 | R$110.04 |
| Watches & Gifts | R$319.58 | R$188.70 |
| Computer Accessories | R$135.76 | R$110.05 |
| Garden Tools | R$372.67 | R$96.70 |

The category analysis suggested differences in both category composition and average prices within categories.

However, category-level comparisons alone cannot establish whether customers paid different prices for identical products.

## 4.3 Product Mix Analysis

**File:** `03_product_mix_analysis.sql`

This stage investigated whether PB customers were purchasing more expensive products or whether identical products were priced differently across the two states.

### Matched product analysis

Products were matched using `product_id` and compared across PB and SP.

Results:

| Metric | Result |
|---|---:|
| Matched Products | 305 |
| PB Units | 389 |
| SP Units | 4,722 |
| PB Weighted Average Price | R$151.98 |
| SP Weighted Average Price | R$103.90 |
| Difference | R$48.08 |

### Price and product mix decomposition

A symmetric decomposition method was used to separate the weighted average price difference into:

1. Price effect: differences in average prices for matched products.
2. Product mix effect: differences in the quantities purchased across matched products.

| Component | Contribution |
|---|---:|
| Price Effect | R$0.87 |
| Product Mix Effect | R$47.21 |
| Total Difference | R$48.08 |

Approximately 98.2% of the weighted price difference was associated with product mix.

This suggests that the difference in purchasing composition was substantially more important than the average price difference for matched products.

### PB-only observed products

A separate analysis identified products purchased in PB but not observed among SP purchases.

These products generated approximately R$53,467.27 in PB revenue, representing 47.49% of PB item revenue.

Important: these are products not observed in SP purchases within this dataset, not proof that those products were unavailable in SP.

Seller-state analysis also showed that SP-origin sellers contributed approximately R$27,191.22 of the PB-only product group's revenue.

This suggested that regional customer demand and seller location should be investigated together.

# 5. Shipping and Logistics Analysis

**File:** `04_shipping_analysis.sql`

The purpose was to investigate whether longer shipping distances and differences in product weight were associated with higher freight charges.

## 5.1 Shipping Distance Calculation

Shipping distance was estimated using customer and seller ZIP-code geographic coordinates.

The Haversine formula was implemented using PostgreSQL's trigonometric functions.

The formula calculates straight-line geographic distance between two coordinates:

\[
a=\sin^2\left(\frac{\Delta\phi}{2}\right)
+\cos(\phi_1)\cos(\phi_2)
\sin^2\left(\frac{\Delta\lambda}{2}\right)
\]

\[
d=2R\arctan2(\sqrt{a},\sqrt{1-a})
\]

Where:

- \(\phi_1,\phi_2\) represent latitude.
- \(\lambda_1,\lambda_2\) represent longitude.
- \(R\) represents Earth's approximate radius.
- \(d\) represents estimated straight-line distance.

ZIP-prefix coordinates were aggregated before calculating distances to avoid duplicate geographic joins.

### Results

| Metric | PB | SP |
|---|---:|---:|
| Analysed Items | 580 | 46,342 |
| Average Distance | 2,098.08 km | 247.65 km |
| Average Freight | R$42.96 | R$15.11 |

PB's average shipping distance was approximately 8.5 times higher than SP's.

These distances are geographic estimates, not actual courier route distances.

## 5.2 Product Weight and Freight

Pearson correlation was used to examine the relationship between product weight and freight charges.

| Metric | PB | SP |
|---|---:|---:|
| Average Product Weight | 2,236.58 g | 2,035.01 g |
| Average Freight | R$43.09 | R$15.12 |
| Weight-Freight Correlation | 0.745 | 0.655 |

Product weight was positively correlated with freight in both states.

However, PB's average product weight was only approximately 9.4% higher, while its average freight was substantially higher.

This indicated that product weight alone was unlikely to explain the freight difference.

## 5.3 Seller Location and Regional Coverage

Seller locations were compared against customer states to identify local and external sourcing patterns.

| State | Source | Items | Average Freight |
|---|---|---:|---:|
| PB | External | 579 | R$43.01 |
| PB | Local | 1 | R$9.63 |
| SP | External | 10,972 | R$21.30 |
| SP | Local | 35,370 | R$13.20 |

PB had only one eligible locally sourced item in this analysis.

This indicates extremely limited observed local sourcing in the sample.

However, the single PB local observation is insufficient for a reliable local-versus-external performance comparison.

### Seller-state investigation

Among PB's 580 eligible shipping items:

- SP-origin sellers accounted for 382 items.
- MG accounted for 58 items.
- PR accounted for 46 items.
- RJ accounted for 24 items.
- SC accounted for 20 items.

SP-origin sellers represented approximately 65.9% of the analysed PB items.

This highlighted the importance of investigating regional seller acquisition and alternative fulfilment arrangements.

# 6. Delivery Performance and Customer Reviews

**File:** `05_delivery_review_analysis.sql`

The objective was to investigate delivery delays and their association with customer satisfaction.

## 6.1 Delivery Performance

Delivery time was calculated using the difference between purchase and customer-delivery timestamps.

An order was classified as delayed when its actual delivery date was later than its estimated delivery date.

### Results

| Metric | PB | SP |
|---|---:|---:|
| Delivered Orders | 517 | 40,494 |
| Average Delivery Time | 20.43 days | 8.76 days |
| Delayed Orders | 57 | 2,387 |
| Delay Rate | 11.03% | 5.89% |

The delivery dataset included delivered orders with usable delivery timestamps.

The slightly different SP delivered-order count reflects the scope of the delivery analysis.

## 6.2 Delivery Delays and Review Scores

Review records were aggregated at order level before joining to delivery data.

This prevented orders with multiple reviews from multiplying order records.

Negative reviews were defined as scores less than or equal to 2.

### Results

| State | Delivery Status | Orders with Reviews | Average Score | Negative Review Rate |
|---|---|---:|---:|---:|
| PB | On Time | 457 | 4.27 | 9.63% |
| PB | Delayed | 55 | 2.47 | 58.18% |
| SP | On Time | 37,917 | 4.33 | 8.54% |
| SP | Delayed | 2,349 | 2.91 | 44.57% |

The results showed a strong association between delayed delivery and lower customer review scores.

However, this analysis does not establish that delivery delays alone caused lower customer ratings.

# 7. Python Statistical Validation

**File:** `notebooks/statistical_validation.ipynb`

Python was used to validate analytical findings and investigate the relationships between shipping characteristics and freight charges.

Libraries included:

- Pandas
- NumPy
- SciPy
- Statsmodels
- Matplotlib
- Seaborn

## 7.1 Hypothesis Testing: Delivery Delays and Reviews

Two statistical tests were applied.

**Mann–Whitney U Test**

Used to compare review-score distributions between delayed and on-time orders.

**Fisher's Exact Test**

Used to investigate the association between delivery status and negative reviews.

### Results

| State | Mann–Whitney p-value | Fisher's Exact p-value |
|---|---:|---:|
| PB | 5.78 × 10⁻¹⁵ | 8.01 × 10⁻¹⁶ |
| SP | Below numerical display precision | Below numerical display precision |

Both states showed statistically significant differences and associations.

### Odds ratios

| State | Odds Ratio | 95% Confidence Interval |
|---|---:|---:|
| PB | 13.06 | 7.03–24.26 |
| SP | 8.61 | 7.88–9.41 |

Delayed orders had substantially higher odds of receiving negative reviews in both states.

The odds ratios should not be interpreted as causal effects or compared directly to conclude that delays have a stronger effect in PB. A separate statistical comparison would be needed for that conclusion.

## 7.2 Multiple Linear Regression: Freight Drivers

A regression model was developed to investigate the relationship between freight charges and:

- Shipping distance.
- Product weight.
- Customer state.
- Seller state.

The model used ordinary least squares with standard errors clustered by order ID.

### Model specification

\[
Freight_i =
\beta_0 +
\beta_1 Distance_i +
\beta_2 Weight_i +
\beta_3 PB_i +
SellerState_i +
\epsilon_i
\]

### Model results

| Metric | Result |
|---|---:|
| Observations | 46,918 |
| Order Clusters | 40,920 |
| R-squared | 0.5563 |
| Adjusted R-squared | 0.5561 |

Selected coefficients:

| Variable | Coefficient | Interpretation |
|---|---:|---|
| Distance | 0.00924 | Approximately R$9.24 per additional 1,000 km |
| Product Weight | 0.001997 | Approximately R$2 per additional kg |
| PB Indicator | +R$9.76 | Conditional coefficient in this model |

The distance and weight coefficients were statistically significant.

The initial model suggested a positive conditional PB coefficient.

However, further diagnostics revealed important limitations.

## 7.3 Model Diagnostics

### Multicollinearity

Variance Inflation Factors for numerical predictors:

| Variable | VIF |
|---|---:|
| Distance | 1.55 |
| Product Weight | 1.00 |
| PB Indicator | 1.55 |

These values did not indicate substantial multicollinearity among the examined numerical predictors.

### Heteroskedasticity

The Breusch–Pagan test indicated heteroskedasticity.

Residual analysis also showed:

- Unequal residual variance.
- A positive long tail.
- Extreme observations.
- Deviations from normality.

Clustered standard errors were used to account for within-order dependence, but they do not eliminate all model limitations.

### Alternative Model Checks

Additional models were evaluated:

| Model | PB Coefficient |
|---|---:|
| Without Distance | +R$26.18 |
| Original Linear Model | +R$9.76 |
| Winsorised Linear Model | +R$5.15 |

A log-transformed freight model produced a negative PB coefficient of -0.1846.

The disagreement between model specifications showed that the adjusted PB coefficient was sensitive to modelling choices.

## 7.4 Limited Common Support in Shipping Distance

One of the most important findings from the statistical validation was the difference in shipping-distance distributions.

| Percentile | PB Distance | SP Distance |
|---|---:|---:|
| 5th | 1,540.66 km | 10.32 km |
| 25th | 2,039.39 km | 47.94 km |
| 50th | 2,173.53 km | 163.88 km |
| 75th | 2,221.67 km | 366.11 km |
| 95th | 2,599.57 km | 677.76 km |

Only 21 of the 580 PB observations had shipping distances within SP's 99th percentile.

This indicates very limited overlap between the two states' shipping-distance distributions.

Consequently, the regression-adjusted PB coefficient should not be treated as a reliable independent market premium.

**Final statistical interpretation:** Longer shipping distance and product weight are associated with freight charges, but the available data does not support a robust causal estimate of the independent effect of PB location on freight.

# 8. Power BI Dashboard

**Report:** `reports/olist_dashboard.pbix`

Power BI was used to transform the analytical findings into an interactive business intelligence report.

## Data Modelling

The main tables were imported from PostgreSQL and connected using one-to-many relationships.

The geographic distance analysis CSV was imported separately for shipping visualizations.

## DAX Measures

Several measures were created to calculate business metrics dynamically.

### Delivered Orders

```dax
Delivered Orders =
CALCULATE(
    DISTINCTCOUNT('public.orders'[order_id]),
    'public.orders'[order_status] = "delivered"
)
```

### Delivered Item Revenue

```dax
Delivered Item Revenue =
CALCULATE(
    SUM('public.order_items'[price]),
    'public.orders'[order_status] = "delivered"
)
```

### Delivered Freight

```dax
Delivered Freight =
CALCULATE(
    SUM('public.order_items'[freight_value]),
    'public.orders'[order_status] = "delivered"
)
```

### Delivered Customer Spend

```dax
Delivered Customer Spend =
[Delivered Item Revenue] + [Delivered Freight]
```

### Delivered Average Order Value

```dax
Delivered Average Order Value =
DIVIDE(
    [Delivered Customer Spend],
    [Delivered Orders]
)
```

### Delay Rate

```dax
Delay Rate =
DIVIDE(
    [Delayed Orders],
    [Delivered Orders]
)
```

Additional measures were created for average delivery time, average item price, average freight per order, freight share and hypothetical freight savings.

## Dashboard Pages

### Page 1 — Market Overview

- Delivered order and spending KPIs.
- Average order value comparison between PB and SP.
- Freight share comparison.
- Product category revenue mix.

### Page 2 — Logistics & Delivery

- Average delivery time.
- Delivery delay rate.
- Shipping distance versus freight scatter plot.
- Delivery reliability versus customer satisfaction.

### Page 3 — Business Opportunities

- Top 10 product categories in PB.
- PB freight expenditure by seller state.
- Hypothetical freight-reduction scenarios.
- Strategic business recommendations.

# 9. Scenario Analysis

Scenario analysis was used to estimate the potential impact of reducing customer-paid freight charges.

The analysis used 580 eligible PB shipping items.

### Baseline

- Total freight: R$24,914.28
- Average freight per item: R$42.96

### Hypothetical scenarios

| Reduction | Potential Savings | Remaining Freight |
|---|---:|---:|
| 10% | R$2,491.43 | R$22,422.85 |
| 20% | R$4,982.86 | R$19,931.42 |
| 30% | R$7,474.28 | R$17,440.00 |

These scenarios are illustrative planning assumptions, not operational forecasts.

They represent potential reductions in customer-paid freight, not verified reductions in Olist's logistics costs or increases in profit.

# 10. Business Recommendations Derived from the Analysis

The analytical findings support three areas for further business investigation.

### 1. Regional Seller Expansion

Investigate seller acquisition and regional coverage in PB and nearby states.

Prioritise categories with meaningful observed demand, including Health & Beauty, Watches & Gifts, Computer Accessories and Furniture & Decor.

### 2. Logistics Optimisation

Evaluate alternative carrier partnerships, regional fulfilment opportunities and shipping arrangements for long-distance deliveries.

SP-origin shipments account for a substantial share of the analysed PB shipping sample.

### 3. Delivery Reliability

Monitor delayed shipments, investigate route performance and improve delivery estimates.

The strong association between delivery delays and negative reviews highlights the importance of delivery reliability.

Actual implementation decisions would require additional information about seller capacity, carrier rates, operational costs, warehouse expenses and expected demand.

# 11. Analytical Limitations

The following limitations are important when interpreting the findings.

1. **Sample imbalance:** PB has significantly fewer orders than SP, which limits the reliability of some regional comparisons.
2. **Geographic distance:** Haversine distance represents straight-line distance, not actual delivery routes.
3. **Freight interpretation:** Freight values represent customer-paid shipping charges, not confirmed carrier costs or Olist revenue.
4. **Profitability:** Product acquisition costs and complete operating costs are unavailable, so profit cannot be calculated.
5. **Product availability:** Products observed in PB but not SP purchases cannot automatically be classified as unavailable in SP.
6. **Statistical overlap:** PB and SP shipping-distance distributions have limited common support, making adjusted regression comparisons sensitive to extrapolation.
7. **Causality:** Statistical associations between shipping, delays and reviews do not independently establish causal relationships.
8. **Scenario assumptions:** Freight-reduction scenarios are hypothetical and require operational validation.

# 12. Repository Structure

```text
olist-market-logistics-intelligence/
│
├── sql/
│   ├── 01_data_validation.sql
│   ├── 02_spending_analysis.sql
│   ├── 03_product_mix_analysis.sql
│   ├── 04_shipping_analysis.sql
│   └── 05_delivery_review_analysis.sql
│
├── notebooks/
│   └── statistical_validation.ipynb
│
├── reports/
│   └── olist_dashboard.pbix
│
├── data/
├── outputs/
│
├── requirements.txt
├── .gitignore
├── README.md
└── TECHNICAL.md
```

# 13. Reproducibility

To reproduce the analysis:

1. Download the Olist Brazilian E-Commerce Public Dataset.
2. Import the relevant CSV files into PostgreSQL.
3. Execute the SQL scripts in numerical order.
4. Configure the Python virtual environment and install dependencies from `requirements.txt`.
5. Run the statistical validation notebook.
6. Connect Power BI to the PostgreSQL database and load the shipping-analysis CSV.
7. Open the Power BI report and refresh the data after configuring the required connections.

Raw datasets and local environment files are excluded from this repository.

## Dataset Source

[Olist Brazilian E-Commerce Public Dataset — Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

---

**Author:** Aditya Prasad Khadanga  
**Project:** Olist Market & Logistics Intelligence  
**Focus:** SQL | Python | Statistical Analysis | Power BI | Business Intelligence