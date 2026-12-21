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


Bronze Layer (Single Source of Truth): Raw Olist datasets stored in AWS S3 using boto3 and IAM access control (andrey-end-to-end-ecommerce).
---
Transformation & Enrichment (ETL): Built in Python (pandas, SQLAlchemy, psycopg) inside VS Code with isolated virtual environments (venv). Includes data cleaning, deduplication, merge validation, SSL handling, and ViaCEP API integration to enrich missing ZIP codes (CEPs).
---
Gold Layer (Data Warehouse): Star Schema modeled in Neon Serverless PostgreSQL, audited via DBeaver and Python. Structured with Fact tables (fato_vendas, fato_pagamentos, fato_avaliacoes) and Dimensions, plus an English-translated analytical schema (dw_en).
---
Semantic / Analytical Layer: Pre-calculated SQL views to keep DAX measures clean, fast, and maintainable.

🛠️ Tech Stack
Languages: Python, SQL, DAX
Data Engineering: Pandas, SQLAlchemy, psycopg, boto3, ViaCEP API
Cloud & Database: AWS S3, Neon Serverless PostgreSQL, DBeaver
BI & Visualization: Power BI Desktop (Custom 16:9 UI, Navy Blue #112D4E & Vibrant Orange #F26419)
Dev Tools: VS Code, Jupyter Notebooks, Git / GitHub

📊 Dashboard Structure (5 Pages)
Page	Focus	Key Visuals & SQL Views
1. Executive Overview	High-level KPIs & business health	5 KPI Cards (dw_en.vw_kpi_executive_cards), Sales Trend, Top 5 Categories, Payment Methods, Annual Revenue & YoY Growth, Brazil State Map, Delivery Delay Impact
---
2. Commercial & Seasonality	Revenue trends & ordering patterns	Monthly performance, order status summary, seasonality & weekday patterns
---
3. Category & Financial	Product mix & payment behavior	Top categories, ABC/Pareto curve (vw_str_category_abc_pareto), installments & payment share
---
4. Customer & Geography	Regional concentration & retention	Brazil choropleth map (vw_cli_regional_performance), customer retention summary
---
5. Logistics & Satisfaction	Delivery SLA & customer reviews	Route SLA breakdown, Seller Dispatch SLA vs. Volume, On-Time Delivery %, CSAT & review score impact
---

## 📊 Dashboard Preview (5 Pages)

**1. Executive Overview**
  ![Executive Overview](docs/dashboards/1. executive overview.png)

Built in **Power BI Desktop** using a custom 16:9 layout, Navy Blue (`#112D4E`) and Vibrant Orange (`#F26419`) palette, and pre-calculated SQL views from the `dw_en` schema.

<details>
  <summary><b>Click to view Dashboard Screenshots</b></summary>
  <br>
 

  **2. Commercial & Seasonality**
  ![Commercial & Seasonality](docs/dashboards/2. comercial e season.png)

  **3. Category & Financial**
  ![Category & Financial](docs/dashboards/3. category e financial.png)

  **4. Customer & Geography**
  ![Customer & Geography](docs/dashboards/4. customer e geography.png)

  **5. Logistics & Satisfaction**
  ![Logistics & Satisfaction](docs/dashboards/5. logistics e satisfaction.png)

</details>

---
## 🔍 Data Quality & SQL Views Audit

All analytical views in the `dw_en` schema were audited via **DBeaver** and **Python** to validate record counts, null handling, and metric accuracy before connecting to Power BI.

**Commercial KPIs Audit (`vw_audit_comercial`)**
  ![Commercial KPIs Audit](docs/audits/1_views_audit_comercial.png)
  Accounting reconciliation audit between the fact table (fact_sales) and the analytical layer views, proving 0% loss or duplication (fan-out) in the dimensional joins (Sales).

  **Customer KPIs Audit (`vw_audit_customer`)**
  ![Customer KPIs Audit](docs/audits/2_views_audit_customers.png)
  Accounting reconciliation audit between the fact table (fact_sales) and the analytical layer views, proving 0% loss or duplication (fan-out) in the dimensional joins (Customers).

  **Category and Product KPIs Audit (`vw_audit_category_product`)**
  ![Category and Product KPIs Audit](docs/audits/3_views_audit_category_products.png)
  Accounting reconciliation audit between the fact table (fact_sales) and the analytical layer views, proving 0% loss or duplication (fan-out) in the dimensional joins (Category_products).

  **Logistics KPIs Audit (`vw_audit_logistics`)**
  ![Logistics KPIs Audit](docs/audits/4_views_audit_logistics.png)
  Accounting reconciliation audit between the fact table (fact_sales) and the analytical layer views, proving 0% loss or duplication (fan-out) in the dimensional joins (Logistics).

  **Financial KPIs Audit (`vw_audit_financial`)**
  ![Financial KPIs Audit](docs/audits/5_views_audit_Financal.png)
  Accounting reconciliation audit between the fact table (fact_sales) and the analytical layer views, proving 0% loss or duplication (fan-out) in the dimensional joins (Financial).

  **Review KPIs Audit (`vw_audit_review`)**
  ![Review KPIs Audit](docs/audits/6_views_audit_review.png)
  Accounting reconciliation audit between the fact table (fact_sales) and the analytical layer views, proving 0% loss or duplication (fan-out) in the dimensional joins (Reviews).

  **Strategic Area KPIs Audit (`vw_audit_Estrategic_Area`)**
  ![Strategic Area KPIs Audit](docs/audits/7_views_audit_Estrategic_Area.png)
  Accounting reconciliation audit between the fact table (fact_sales) and the analytical layer views, proving 0% loss or duplication (fan-out) in the dimensional joins (Estrategic_Area).

</details>

---
💡 Key Business Insights

GMV & Volume: R$ 15.42M in Total GMV across ~96K delivered orders, with an Average Order Value (AOV) of R$ 137.04.
---
Logistics SLA: 93.23% On-Time Delivery rate; delivery delays significantly drop the average customer review score (overall 4.09).
---
Geographic Concentration: Strong revenue concentration in Southeast Brazil (especially São Paulo), while North/Northeast routes show higher freight-to-price ratios and longer transit times.
---
Payments: Credit cards dominate total paid value and transaction volume, driving installment-based purchases.
---

📂 Repository Structure
├── notebooks/          # ETL & auditing notebooks (Python)
├── sql/                # DDL, Star Schema & analytical views (dw_en)
├── dashboard/          # Power BI (.pbix) & custom SVG/theme assets
├── docs/               # Dashboard screenshots & architecture diagrams
├── .gitignore
├── README.md           # English documentation
└── README.pt-br.md     # Portuguese documentation


---

### 2. `README.pt-br.md` (Português)

```markdown
# 🛒 Olist E-Commerce End-to-End Analytics

[![English](https://img.shields.io/badge/Language-English-blue)](README.md)
[![Portuguese](https://img.shields.io/badge/Language-Portuguese-green)](README.pt-br.md)
![Python](https://img.shields.io/badge/Python-Pandas%20%7C%20SQLAlchemy-3776AB?logo=python&logoColor=white)
![AWS S3](https://img.shields.io/badge/AWS-S3%20(Camada%20Bronze)-232F3E?logo=amazonaws&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-Neon%20Serverless-4169E1?logo=postgresql&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-Dashboard-F2C811?logo=powerbi&logoColor=black)

Projeto ponta a ponta de Engenharia de Dados, Analytics Engineering e Business Intelligence analisando **mais de 100 mil pedidos** do dataset brasileiro da Olist. O pipeline abrange desde a ingestão de dados brutos em Data Lake na nuvem, enriquecimento via API, modelagem dimensional em Data Warehouse serverless, camada analítica em SQL até um dashboard executivo de 5 páginas no Power BI.

---

## 🏗️ Arquitetura e Fluxo de Dados

```text
[CSVs Brutos] ──► [AWS S3 (Camada Bronze)] ──► [ETL Python + API ViaCEP]
                                                        │
                                                        ▼
                                          [Neon Serverless PostgreSQL]
                                            (Camada Gold - Star Schema)
                                            Schema: dw_en (Inglês)
                                                        │
                                                        ▼
                                          [Views Analíticas em SQL]
                                                        │
                                                        ▼
                                          [Power BI (Dashboard 5 Páginas)]

Camada Bronze (Única Fonte de Verdade): Armazenamento dos arquivos brutos da Olist no AWS S3 utilizando boto3 e controle de acesso via IAM.
---
Transformação e Enriquecimento (ETL): Desenvolvido em Python (pandas, SQLAlchemy, psycopg) no VS Code com ambiente virtual isolado (venv). Inclui limpeza, tratamento de duplicidades, validação de merges, estabilidade de conexão SSL e integração com a API ViaCEP para enriquecer CEPs ausentes.
---
Camada Gold (Data Warehouse): Modelagem em Star Schema no Neon Serverless PostgreSQL, auditada via DBeaver e Python. Composta por tabelas fato (fato_vendas, fato_pagamentos, fato_avaliacoes) e dimensões, além do schema analítico em inglês (dw_en).
---
Camada Analítica SQL: Views SQL pré-calculadas para manter as medidas DAX leves, limpas e de fácil manutenção.
---
🛠️ Tecnologias Utilizadas
Linguagens: Python, SQL, DAX
Engenharia de Dados: Pandas, SQLAlchemy, psycopg, boto3, API ViaCEP
Cloud e Banco de Dados: AWS S3, Neon Serverless PostgreSQL, DBeaver
BI e Visualização: Power BI Desktop (Layout 16:9 customizado, paleta Azul-Marinho #112D4E e Laranja Vibrante #F26419)
Ferramentas de Desenvolvimento: VS Code, Jupyter Notebooks, Git / GitHub
---
📊 Estrutura do Dashboard (5 Páginas)

Página	Foco	Principais Visuais e Views SQL
1. Executive Overview	KPIs executivos e saúde do negócio	5 KPI Cards (dw_en.vw_kpi_executive_cards), Sales Trend, Top 5 Categories, Payment Methods, Annual Revenue & YoY Growth, Mapa do Brasil, Delivery Delay Impact

2. Commercial & Seasonality	Tendências de receita e sazonalidade	Desempenho mensal, resumo de status dos pedidos, sazonalidade e dias da semana

3. Category & Financial	Mix de produtos e pagamentos	Top categorias, Curva ABC/Pareto (vw_str_category_abc_pareto), parcelamentos e meios de pagamento

4. Customer & Geography	Concentração regional e retenção	Mapa coroplético do Brasil (vw_cli_regional_performance) e retenção de clientes

5. Logistics & Satisfaction	SLA de entrega e satisfação	Tempo de despacho e trânsito por rota, SLA de sellers vs. volume, On-Time Delivery % e impacto do atraso na nota
---
## 📊 Prévia do Dashboard (5 Páginas)

Desenvolvido no **Power BI Desktop** com layout customizado 16:9, paleta Azul-Marinho (`#112D4E`) e Laranja Vibrante (`#F26419`), e views SQL pré-calculadas do schema `dw_en`.

**1. Executive Overview**
![Executive Overview](docs/dashboards/1. executive overview.png)

Desenvolvido no **Power BI Desktop** com layout customizado 16:9, paleta Azul-Marinho (`#112D4E`) e Laranja Vibrante (`#F26419`), e views SQL pré-calculadas do schema `dw_en`.

<details>
  <summary><b>Clique para visualizar os prints do Dashboard</b></summary>
  <br>

  **2. Commercial & Seasonality**
  ![Commercial & Seasonality](docs/dashboards/2. comercial e season.png)

  **3. Category & Financial**
  ![Category & Financial](docs/dashboards/3. category e financial.png)

  **4. Customer & Geography**
  ![Customer & Geography](docs/dashboards/4. customer e geography.png)

  **5. Logistics & Satisfaction**
  ![Logistics & Satisfaction](docs/dashboards/5. logistics e satisfaction.png)

</details>
---
## 🔍 Qualidade de Dados e Auditoria das Views SQL

Todas as views analíticas do schema `dw_en` foram auditadas via **DBeaver** e **Python** para validar contagem de registros, tratamento de nulos e precisão das métricas antes da conexão com o Power BI.

<details>
  <summary><b>Clique para visualizar os prints da Auditoria SQL</b></summary>
  <br>

  **Auditoria de KPIs Comerciais (`vw_audit_comercial`)**
  ![Auditoria de KPIs Comerciais](docs/audits/1_views_audit_comercial.png)
  Auditoria de reconciliação contábil entre a tabela fato (fact_sales) e as views da camada analítica, comprovando 0% de perda ou duplicação (fan-out) nos cruzamentos dimensionais (Sales).

  **Auditoria de KPIs de Clientes (`vw_audit_customer`)**
  ![Auditoria de KPIs de Clientes](docs/audits/2_views_audit_customers.png)
  Auditoria de reconciliação contábil entre a tabela fato (fact_sales) e as views da camada analítica, comprovando 0% de perda ou duplicação (fan-out) nos cruzamentos dimensionais (Customers).

  **Auditoria de KPIs de Categorias e Produtos (`vw_audit_category_product`)**
  ![Auditoria de KPIs de Categorias e Produtos](docs/audits/3_views_audit_category_products.png)
  Auditoria de reconciliação contábil entre a tabela fato (fact_sales) e as views da camada analítica, comprovando 0% de perda ou duplicação (fan-out) nos cruzamentos dimensionais (Category_products).

  **Auditoria de KPIs Logísticos (`vw_audit_logistics`)**
  ![Auditoria de KPIs Logísticos](docs/audits/4_views_audit_logistics.png)
  Auditoria de reconciliação contábil entre a tabela fato (fact_sales) e as views da camada analítica, comprovando 0% de perda ou duplicação (fan-out) nos cruzamentos dimensionais (Logistics).

  **Auditoria de KPIs Financeiros (`vw_audit_financial`)**
  ![Auditoria de KPIs Financeiros](docs/audits/5_views_audit_Financal.png)
  Auditoria de reconciliação contábil entre a tabela fato (fact_sales) e as views da camada analítica, comprovando 0% de perda ou duplicação (fan-out) nos cruzamentos dimensionais (Financial).

  **Auditoria de KPIs de Avaliações (`vw_audit_review`)**
  ![Auditoria de KPIs de Avaliações](docs/audits/6_views_audit_review.png)
  Auditoria de reconciliação contábil entre a tabela fato (fact_sales) e as views da camada analítica, comprovando 0% de perda ou duplicação (fan-out) nos cruzamentos dimensionais (Reviews).


  **Auditoria de KPIs da Área Estratégica (`vw_audit_Estrategic_Area`)**
  ![Auditoria de KPIs da Área Estratégica](docs/audits/7_views_audit_Estrategic_Area.png)
  Auditoria de reconciliação contábil entre a tabela fato (fact_sales) e as views da camada analítica, comprovando 0% de perda ou duplicação (fan-out) nos cruzamentos dimensionais (Estrategic_Area).

</details>

---
💡 Principais Insights de Negócio

GMV e Volume: R$ 15,42 Mi em GMV total ao longo de ~96 mil pedidos entregues, com Ticket Médio (AOV) de R$ 137,04.
---
SLA Logístico: Taxa de entrega no prazo (On-Time Delivery) de 93,23%; atrasos derrubam significativamente a nota média de avaliação (média geral de 4,09).
---
Concentração Geográfica: Forte concentração de receita no Sudeste (com destaque para São Paulo), enquanto rotas Norte/Nordeste apresentam maior razão frete/preço e prazos mais longos.
---
Pagamentos: Cartão de crédito lidera o valor total pago e o volume de transações, impulsionando compras parceladas.

📂 Estrutura do Repositório

├── notebooks/          # Notebooks de ETL e auditoria (Python)
├── sql/                # DDLs, Star Schema e views analíticas (dw_en)
├── dashboard/          # Arquivo Power BI (.pbix) e ícones SVG/tema
├── docs/               # Prints das 5 páginas do dashboard e arquitetura
├── .gitignore
├── README.md           # Documentação em inglês
└── README.pt-br.md     # Documentação em português

👤 Autor

Andrey Silva — Profissional de Análise de Dados/ Cientista de Dados / Engenharia de Dados & Contador 
