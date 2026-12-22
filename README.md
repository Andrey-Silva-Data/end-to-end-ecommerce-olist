# 🛒 Olist E-Commerce End-to-End Analytics

[![English](https://img.shields.io/badge/Language-English-blue)](README.md)
[![Portuguese](https://img.shields.io/badge/Language-Portuguese-green)](README.pt-br.md)
![Python](https://img.shields.io/badge/Python-Pandas%20%7C%20SQLAlchemy-3776AB?logo=python&logoColor=white)
![AWS S3](https://img.shields.io/badge/AWS-S3%20(Bronze%20Layer)-232F3E?logo=amazonaws&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-Neon%20Serverless-4169E1?logo=postgresql&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-Dashboard-F2C811?logo=powerbi&logoColor=black)

End-to-end Data Engineering, Analytics Engineering, and Business Intelligence project analyzing **100,000+ e-commerce orders** from the Brazilian Olist dataset. The pipeline covers raw data ingestion into a cloud data lake, automated data enrichment via API, dimensional modeling in a serverless Data Warehouse, SQL analytical views, and a 5-page executive Power BI dashboard.

---

## 🏗️ Architecture & Data Flow

```text
[Raw CSVs] ──► [AWS S3 (Bronze Layer)] ──► [Python ETL + ViaCEP API]
                                                    │
                                                    ▼
                                      [Neon Serverless PostgreSQL]
                                        (Gold Layer - Star Schema)
                                        Schema: dw_en (English)
                                                    │
                                                    ▼
                                      [SQL Analytical Views]
                                                    │
                                                    ▼
                                      [Power BI (5-Page Dashboard)]
```
---

Bronze Layer (Single Source of Truth): Raw Olist datasets stored in AWS S3 using boto3 and IAM access control (andrey-end-to-end-ecommerce).


Transformation & Enrichment (ETL): Built in Python (pandas, SQLAlchemy, psycopg) inside VS Code with isolated virtual environments (venv). Includes data cleaning, deduplication, merge validation, SSL handling, and ViaCEP API integration to enrich missing ZIP codes (CEPs).


Gold Layer (Data Warehouse): Star Schema modeled in Neon Serverless PostgreSQL, audited via DBeaver and Python. Structured with Fact tables (fato_vendas, fato_pagamentos, fato_avaliacoes) and Dimensions, plus an English-translated analytical schema (dw_en).


Semantic / Analytical Layer: Pre-calculated SQL views to keep DAX measures clean, fast, and maintainable.

---

## 🛠️ Tech Stack

Languages: Python, SQL, DAX

Data Engineering: Pandas, SQLAlchemy, psycopg, boto3, ViaCEP API

Cloud & Database: AWS S3, Neon Serverless PostgreSQL, DBeaver

BI & Visualization: Power BI Desktop (Custom 16:9 UI, Navy Blue #112D4E & Vibrant Orange #F26419)

Dev Tools: VS Code, Jupyter Notebooks, Git / GitHub

---

## 📊 Dashboard Structure (5 Pages)

## Key Visuals & SQL Views

1. Executive Overview,High-level KPIs & business health,"5 KPI Cards (dw_en.vw_kpi_executive_cards), Sales Trend, Top 5 Categories, Payment Methods, Annual Revenue & YoY Growth, Brazil State Map, Delivery Delay Impact"


2. Commercial & Seasonality,Revenue trends & ordering patterns,"Monthly performance, order status summary, seasonality & weekday patterns"


3. Category & Financial,Product mix & payment behavior,"Top category"


4. Customer & Geography,Regional concentration & retention,"Brazil choropleth map (vw_cli_regional_performance), customer retention summary"


5. Logistics & Satisfaction,Delivery SLA & customer reviews,"Route SLA breakdown, Seller Dispatch SLA vs. Volume, On-Time Delivery %, CSAT & review score impact"


## 📊 Dashboard Preview (5 Pages)

**1. Executive Overview**
![Executive Overview](docs/dashboard/1.%20executive%20overview.png)

Built in **Power BI Desktop** using a custom 16:9 layout, Navy Blue (`#112D4E`) and Vibrant Orange (`#F26419`) palette, and pre-calculated SQL views from the `dw_en` schema.

<details>
<summary><b>Click to view Dashboard Screenshots</b></summary>

**2. Commercial & Seasonality**
![Commercial & Seasonality](docs/dashboard/2.%20comercial%20e%20season.png)

**3. Category & Financial**
![Category & Financial](docs/dashboard/3.%20category%20e%20financial.png)

**4. Customer & Geography**
![Customer & Geography](docs/dashboard/4.%20customer%20e%20geography.png)

**5. Logistics & Satisfaction**
![Logistics & Satisfaction](docs/dashboard/5.%20logistics%20e%20satisfaction.png)

</details>


## 🔍 Data Quality & SQL Views Audit

All analytical views in the `dw_en` schema were audited via **DBeaver** and **Python** to validate record counts, null handling, and metric accuracy before connecting to Power BI.

**Commercial KPIs Audit (`vw_audit_comercial`)**
  ![Commercial KPIs Audit](docs/audits/1_views_audit_comercial.png)
  Accounting reconciliation audit between the fact table (fact_sales) and the analytical layer views, proving 0% loss or duplication (fan-out) in the dimensional joins (Sales).

---

  **Customer KPIs Audit (`vw_audit_customer`)**
  ![Customer KPIs Audit](docs/audits/2_views_audit_customers.png)
  Accounting reconciliation audit between the fact table (fact_sales) and the analytical layer views, proving 0% loss or duplication (fan-out) in the dimensional joins (Customers).

---

  **Category and Product KPIs Audit (`vw_audit_category_product`)**
  ![Category and Product KPIs Audit](docs/audits/3_views_audit_category_products.png)
  Accounting reconciliation audit between the fact table (fact_sales) and the analytical layer views, proving 0% loss or duplication (fan-out) in the dimensional joins (Category_products).

---

  **Logistics KPIs Audit (`vw_audit_logistics`)**
  ![Logistics KPIs Audit](docs/audits/4_views_audit_logistics.png)
  Accounting reconciliation audit between the fact table (fact_sales) and the analytical layer views, proving 0% loss or duplication (fan-out) in the dimensional joins (Logistics).

---

  **Financial KPIs Audit (`vw_audit_financial`)**
  ![Financial KPIs Audit](docs/audits/5_views_audit_Financal.png)
  Accounting reconciliation audit between the fact table (fact_sales) and the analytical layer views, proving 0% loss or duplication (fan-out) in the dimensional joins (Financial).

---

  **Review KPIs Audit (`vw_audit_review`)**
  ![Review KPIs Audit](docs/audits/6_views_audit_review.png)
  Accounting reconciliation audit between the fact table (fact_sales) and the analytical layer views, proving 0% loss or duplication (fan-out) in the dimensional joins (Reviews).

---

  **Strategic Area KPIs Audit (`vw_audit_Estrategic_Area`)**
  ![Strategic Area KPIs Audit](docs/audits/7_views_audit_Estrategic_Area.png)
  Accounting reconciliation audit between the fact table (fact_sales) and the analytical layer views, proving 0% loss or duplication (fan-out) in the dimensional joins (Estrategic_Area).

</details>

---

## 💡 Key Business Insights

GMV & Volume: R$ 15.42M in Total GMV across ~96K delivered orders, with an Average Order Value (AOV) of R$ 137.04.


Logistics SLA: 93.23% On-Time Delivery rate; delivery delays significantly drop the average customer review score (overall 4.09).


Geographic Concentration: Strong revenue concentration in Southeast Brazil (especially São Paulo), while North/Northeast routes show higher freight-to-price ratios and longer transit times.


Payments: Credit cards dominate total paid value and transaction volume, driving installment-based purchases.

---

## 📖 Executive Storytelling & Business Insights

### 1. The Commercial Engine: Scale, Cadence & Category Mix

* **Business Hook:** Olist operates at substantial marketplace scale (**R$ 15.42M in Total GMV**, **~96K delivered orders**, and a **R$ 137.04 AOV**), yet revenue momentum depends heavily on timing, category affinity, and installment-friendly checkout.

* **Dashboard Evidence:**

  * **Demand & Mix:** Top-selling categories are led by **Watches & Gifts**, **Housewares**, and **Telephony**, while credit cards anchor both total paid value and transaction volume.

  * **Seasonality & Cadence (Page 2):** Revenue peaks in **Autumn**, followed by **Winter**. Purchase behavior follows a clear weekday rhythm: **Monday** leads overall (driven by **Beauty**), followed by **Tuesday** (**Watches & Gifts**), **Wednesday** (**Bed, Bath & Table**), with **Tuesday** re-emerging as a secondary peak for **Sports & Leisure**.

* **Accounting & Operational Lens:** Pairing high-ticket/gift categories with credit card installments protects conversion, while concentrating promotional budgets around Autumn/Winter and early-week category spikes improves campaign ROAS.

* **Actionable Recommendation:** Align CRM triggers, paid media bids, and seller inventory stocking to the weekday-category matrix (Beauty on Mondays, Watches/Gifts & Sports/Leisure on Tuesdays, Home/Bed-Bath on Wednesdays) ahead of Autumn/Winter.

### 2. Geographic Gravity vs. Logistics Friction

* **Business Hook:** Growth is structurally skewed toward the Southeast core, exposing a classic Brazilian e-commerce trade-off between **revenue density** and **last-mile economics**.

* **Dashboard Evidence:**

  * **Revenue Core:** **São Paulo**, **Rio de Janeiro**, and **Minas Gerais** drive the largest share of revenue.

  * **Fulfillment & Freight Gap:** Across **~97K orders**, **95.01%** met the operational on-time mark (with **93.23%** On-Time Delivery on the executive SLA view), averaging **2.78 days** to dispatch and **8.61 days** in transit (**11.4 days** total). North and Northeast corridors suffer higher freight-to-price ratios and longer transit times.

* **Accounting & Operational Lens:** Elevated freight-to-price ratios compress contribution margin on long-haul orders, and reconciliation between fact tables and analytical views ensures SLA variances are not masked by join duplication.

* **Actionable Recommendation:** Deploy regional fulfillment/stocking nodes or hybrid freight subsidies for North/Northeast lanes on high-margin categories (e.g., Watches & Gifts, Telephony) to protect unit economics.

### 3. Customer Satisfaction: Closing the Gap to the 4.50 Target

* **Business Hook:** Delivery delays act as the primary drag on marketplace reputation, turning operational slippages into measurable rating erosion.

* **Dashboard Evidence:** Overall customer satisfaction sits at **4.09–4.16**, trailing the **4.50 target**; late deliveries sharply depress review scores even when baseline on-time performance looks healthy.

* **Accounting & Operational Lens:** Protecting seller dispatch speed (**2.78 days** average) is the lowest-cost lever to stabilize review scores before paying for carrier upgrades.

* **Actionable Recommendation:** Enforce stricter seller dispatch SLAs, proactively communicate revised ETAs on North/Northeast shipments, and audit late-order cohorts by carrier to close the **~0.34–0.41 rating gap** toward **4.50**.

---

## 📂 Repository Structure

├── notebooks/          # ETL & auditing notebooks (Python)

├── sql/                # DDL, Star Schema & analytical views (dw_en)

├── dashboard/          # Power BI (.pbix) & custom SVG/theme assets

├── docs/               # Dashboard screenshots & architecture diagrams

├── .gitignore

├── README.md           # English documentation

└── README.pt-br.md     # Portuguese documentation


---