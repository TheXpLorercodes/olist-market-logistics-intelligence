# Olist Market & Logistics Intelligence

### Understanding Regional E-Commerce Spending, Logistics and Market Opportunities

## 1. Why I Built This Project

E-commerce platforms operate across regions with very different market conditions. Customers may purchase similar products but experience different prices, shipping charges and delivery times depending on where they live.

I wanted to investigate one important business question:

**Why do customers in Paraíba (PB) spend more per order than customers in São Paulo (SP), and does higher delivery cost create a market disadvantage?**

Rather than simply comparing sales figures, I wanted to understand what was driving the differences, identify potential operational challenges and translate the findings into actionable business recommendations.

I selected Paraíba and São Paulo because the dataset showed a substantial difference in their spending and delivery patterns.

## 2. What Did the Analysis Reveal?

### Finding 1: Higher spending does not necessarily mean better market performance

| Metric | Paraíba | São Paulo |
|---|---:|---:|
| Delivered Orders | 517 | 40,501 |
| Average Item Spend / Order | R$217.77 | R$125.12 |
| Average Freight / Order | R$48.84 | R$17.33 |
| Total Spend / Order | R$266.61 | R$142.46 |

Customers in PB spend approximately 87.1% more per delivered order than customers in SP.

However, this does not automatically mean that PB is a more profitable or successful market. Higher customer spending is partly associated with higher product prices and substantially higher delivery charges.

**Business implication:** Looking only at average order value can hide regional disadvantages. Businesses should also evaluate affordability, delivery costs and customer experience.

### Finding 2: Product selection explains most of the price difference

I compared products purchased in both states to investigate whether the same products were more expensive in PB.

Among 305 matched products, the weighted average price difference was R$48.08.

| Component | Contribution |
|---|---:|
| Product price effect | R$0.87 |
| Product mix effect | R$47.21 |

Approximately 98.2% of the difference was associated with product mix.

This suggests that differences in what customers purchase are much more important than differences in average prices for the same matched products.

**Business implication:** Regional pricing decisions should not be based on average order value alone. Product preferences and category-level demand deserve closer attention.

### Finding 3: Logistics creates a substantial regional disadvantage

| Metric | PB | SP |
|---|---:|---:|
| Average Shipping Distance | 2,098 km | 248 km |
| Average Freight per Item | R$42.96 | R$15.11 |
| Average Delivery Time | 20.43 days | 8.76 days |

PB shipments travel approximately 8.5 times farther on average in the analysed sample.

The seller network also shows a major difference: PB has very limited local seller coverage, with most analysed shipments originating outside the state.

**Business implication:** Dependence on distant sellers can make products more expensive to receive and contribute to a less competitive customer experience.

### Finding 4: Delivery delays are associated with lower customer satisfaction

| State | Delivery Status | Average Review Score | Negative Reviews |
|---|---|---:|---:|
| PB | On Time | 4.27 | 9.63% |
| PB | Delayed | 2.47 | 58.18% |
| SP | On Time | 4.33 | 8.54% |
| SP | Delayed | 2.91 | 44.57% |

Delayed orders have substantially lower average review scores in both states.

This is a strong association, not proof that delays alone caused the lower ratings.

**Business implication:** Delivery reliability should be treated as an important part of customer experience, not just a logistics metric.

## 3. What Business Opportunities Did We Identify?

Based on the findings, I identified three areas where Olist could investigate improvements.

### Opportunity 1: Strengthen Regional Seller Coverage

Prioritise seller acquisition and regional coverage in PB and nearby states.

Potential priority categories include:

- Health & Beauty
- Watches & Gifts
- Computer Accessories
- Furniture & Decor

The objective is to reduce dependence on distant sellers while improving product availability and regional fulfilment options.

### Opportunity 2: Optimise Logistics and Shipping

Investigate:

- Regional carrier partnerships.
- Alternative shipping routes.
- Regional fulfilment opportunities.
- Better allocation of sellers based on customer location.

The analysis identified SP-origin shipments as a significant part of PB's shipping activity, making this an important area to investigate.

### Opportunity 3: Improve Delivery Reliability

Introduce better monitoring of delayed shipments and investigate routes with recurring delivery problems.

Potential actions include:

- Monitoring carrier performance.
- Improving estimated delivery dates.
- Identifying frequently delayed routes.
- Prioritising shipments at risk of missing delivery estimates.

## 4. What Could the Financial Impact Look Like?

I created hypothetical freight-reduction scenarios using the PB shipping-analysis sample.

| Scenario | Potential Customer Freight Savings |
|---|---:|
| 10% Reduction | R$2,491.43 |
| 20% Reduction | R$4,982.86 |
| 30% Reduction | R$7,474.28 |

A 20% reduction represents approximately R$4,982.86 in potential customer-paid freight savings across the analysed sample.

These are planning scenarios, not guaranteed savings or estimates of Olist's profit. Actual feasibility would require carrier quotations, operational costs and implementation analysis.

## 5. Final Business Perspective

The analysis suggests that PB's higher customer spending is not simply a sign of stronger market performance.

Product mix explains much of the observed price difference, while long shipping distances, limited local seller coverage and longer delivery times highlight potential market disadvantages.

The opportunity is not merely to increase sales. It is to make the regional customer experience more competitive through better seller coverage, more efficient logistics and reliable delivery.

**The central takeaway: Regional growth should be measured not only by how much customers spend, but also by how efficiently and reliably the marketplace serves them.**

## 6. Project Deliverables

- PostgreSQL analysis and data validation.
- Python statistical validation and modelling.
- Power BI interactive dashboard.
- Business findings and recommendations.
- Technical documentation covering methodology and limitations.

## Dataset

Olist Brazilian E-Commerce Public Dataset  
[Kaggle – Brazilian E-Commerce Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)


##Dashboard

## Dashboard Preview

### 1. Market Overview
![Market Overview](screenshots/market_overview.png)

### 2. Logistics & Delivery
![Logistics and Delivery](screenshots/logistics_delivery.png)

### 3. Business Opportunities
![Business Opportunities](screenshots/business_opportunities.png)

## Author

**Aditya Prasad Khadanga**  
B.Tech Computer Science Graduate | Data Analyst
