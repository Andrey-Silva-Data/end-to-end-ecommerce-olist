# 🛒 Olist E-Commerce End-to-End Analytics

[![English](https://img.shields.io/badge/Language-English-blue)](README.md)
[![Portuguese](https://img.shields.io/badge/Language-Portuguese-green)](README.pt-br.md)
![Python](https://img.shields.io/badge/Python-Pandas%20%7C%20SQLAlchemy-3776AB?logo=python&logoColor=white)
![AWS S3](https://img.shields.io/badge/AWS-S3%20(Camada%20Bronze)-232F3E?logo=amazonaws&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-Neon%20Serverless-4169E1?logo=postgresql&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-Dashboard-F2C811?logo=powerbi&logoColor=black)

Projeto ponta a ponta de Engenharia de Dados, Analytics Engineering e Business Intelligence analisando **mais de 100.000 pedidos de e-commerce** do dataset brasileiro da Olist. O pipeline abrange a ingestão de dados brutos em um Data Lake na nuvem, enriquecimento automatizado via API, modelagem dimensional em um Data Warehouse serverless, views analíticas em SQL e um dashboard executivo de 5 páginas no Power BI.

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
```

Camada Bronze (Única Fonte de Verdade): Datasets brutos da Olist armazenados no AWS S3 utilizando boto3 e controle de acesso via IAM (andrey-end-to-end-ecommerce).


Transformação e Enriquecimento (ETL): Desenvolvido em Python (pandas, SQLAlchemy, psycopg) no VS Code com ambiente virtual isolado (venv). Inclui limpeza de dados, desduplicação, validação de merges, tratamento de SSL e integração com a API ViaCEP para enriquecer CEPs ausentes.


Camada Gold (Data Warehouse): Star Schema modelado no Neon Serverless PostgreSQL, auditado via DBeaver e Python. Estruturado com tabelas Fato (fato_vendas, fato_pagamentos, fato_avaliacoes) e Dimensões, além de um schema analítico traduzido para o inglês (dw_en).


Camada Semântica / Analítica: Views SQL pré-calculadas para manter as medidas DAX limpas, rápidas e de fácil manutenção.

---

## 🛠️ Stack Tecnológica

Linguagens: Python, SQL, DAX

Engenharia de Dados: Pandas, SQLAlchemy, psycopg, boto3, API ViaCEP

Cloud e Banco de Dados: AWS S3, Neon Serverless PostgreSQL, DBeaver

BI e Visualização: Power BI Desktop (UI 16:9 customizada, Azul-Marinho #112D4E e Laranja Vibrante #F26419)

Ferramentas de Desenvolvimento: VS Code, Jupyter Notebooks, Git / GitHub

---

## Principais Visuais e Views SQL

1. Executive Overview,KPIs executivos e saúde do negócio,"5 KPI Cards (dw_en.vw_kpi_executive_cards), Sales Trend, Top 5 Categories, Payment Methods, Annual Revenue & YoY Growth, Mapa do Brasil por Estado, Delivery Delay Impact"


2. Commercial & Seasonality,Tendências de receita e padrões de pedidos,"Desempenho mensal, resumo de status dos pedidos, sazonalidade e padrões por dia da semana"


3. Category & Financial,Mix de produtos e comportamento de pagamento,"Top categorias, análise financeira e meios de pagamento"


4. Customer & Geography,Concentração regional e retenção,Mapa coroplético do Brasil (vw_cli_regional_performance) e resumo de retenção de clientes


5. Logistics & Satisfaction,SLA de entrega e avaliações de clientes,"Detalhamento de SLA por rota, SLA de despacho do vendedor vs. volume, On-Time Delivery %, CSAT e impacto na nota de avaliação"

**1. Executive Overview**

![Executive Overview](docs/dashboard/1.%20executive%20overview.png)

Desenvolvido no Power BI Desktop com layout customizado 16:9, paleta Azul-Marinho (#112D4E) e Laranja Vibrante (#F26419), e views SQL pré-calculadas do schema dw_en.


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

## 🔍 Qualidade de Dados e Auditoria das Views SQL

Todas as views analíticas do schema dw_en foram auditadas via DBeaver e Python para validar contagem de registros, tratamento de nulos e precisão das métricas antes da conexão com o Power BI.



Auditoria de KPIs Comerciais (vw_audit_comercial)
**Commercial KPIs Audit (`vw_audit_comercial`)**
  ![Commercial KPIs Audit](docs/audits/1_views_audit_comercial.png)

Auditoria de reconciliação contábil entre a tabela fato (fact_sales) e as views da camada analítica, comprovando 0% de perda ou duplicação (fan-out) nos cruzamentos dimensionais (Sales).

---

Auditoria de KPIs de Clientes (vw_audit_customer)
 **Customer KPIs Audit (`vw_audit_customer`)**
  ![Customer KPIs Audit](docs/audits/2_views_audit_customers.png)
Auditoria de reconciliação contábil entre a tabela fato (fact_sales) e as views da camada analítica, comprovando 0% de perda ou duplicação (fan-out) nos cruzamentos dimensionais (Customers).

---

Auditoria de KPIs de Categorias e Produtos (vw_audit_category_product)
 **Category and Product KPIs Audit (`vw_audit_category_product`)**
  ![Category and Product KPIs Audit](docs/audits/3_views_audit_category_products.png)
Auditoria de reconciliação contábil entre a tabela fato (fact_sales) e as views da camada analítica, comprovando 0% de perda ou duplicação (fan-out) nos cruzamentos dimensionais (Category_products).

---

Auditoria de KPIs Logísticos (vw_audit_logistics)
**Logistics KPIs Audit (`vw_audit_logistics`)**
  ![Logistics KPIs Audit](docs/audits/4_views_audit_logistics.png)
Auditoria de reconciliação contábil entre a tabela fato (fact_sales) e as views da camada analítica, comprovando 0% de perda ou duplicação (fan-out) nos cruzamentos dimensionais (Logistics).

---

Auditoria de KPIs Financeiros (vw_audit_financial)
**Financial KPIs Audit (`vw_audit_financial`)**
  ![Financial KPIs Audit](docs/audits/5_views_audit_Financal.png)
Auditoria de reconciliação contábil entre a tabela fato (fact_sales) e as views da camada analítica, comprovando 0% de perda ou duplicação (fan-out) nos cruzamentos dimensionais (Financial).

---

Auditoria de KPIs de Avaliações (vw_audit_review)
**Review KPIs Audit (`vw_audit_review`)**
  ![Review KPIs Audit](docs/audits/6_views_audit_review.png)
Auditoria de reconciliação contábil entre a tabela fato (fact_sales) e as views da camada analítica, comprovando 0% de perda ou duplicação (fan-out) nos cruzamentos dimensionais (Reviews).

---

Auditoria de KPIs da Área Estratégica (vw_audit_Estrategic_Area)
 **Strategic Area KPIs Audit (`vw_audit_Estrategic_Area`)**
  ![Strategic Area KPIs Audit](docs/audits/7_views_audit_Estrategic_Area.png)
Auditoria de reconciliação contábil entre a tabela fato (fact_sales) e as views da camada analítica, comprovando 0% de perda ou duplicação (fan-out) nos cruzamentos dimensionais (Estrategic_Area).

---

## 💡 Principais Insights de Negócio

GMV e Volume: R$ 15,42 Mi em GMV Total ao longo de ~96 mil pedidos entregues, com Ticket Médio (AOV) de R$ 137,04.


SLA Logístico: Taxa de entrega no prazo (On-Time Delivery) de 93,23%; atrasos nas entregas derrubam significativamente a nota média de avaliação dos clientes (média geral de 4,09).


Concentração Geográfica: Forte concentração de receita no Sudeste do Brasil (especialmente São Paulo), enquanto rotas do Norte/Nordeste apresentam maior razão frete/preço e tempos de trânsito mais longos.


Pagamentos: Cartões de crédito dominam o valor total pago e o volume de transações, impulsionando compras parceladas.

---

## 📖 Storytelling Executivo e Insights de Negócio


### 1. Motor Comercial: Escala, Cadência e Mix de Categorias

* **Gancho de Negócio:** A Olist opera em escala relevante de marketplace (**R$ 15,42 Mi de GMV Total**, **~96 mil pedidos entregues** e **Ticket Médio de R$ 137,04**), mas a tração de receita depende fortemente de janela temporal, afinidade por categoria e parcelamento.

* **Evidência nos Gráficos:**

  * **Volume e Mix:** As categorias mais vendidas são lideradas por **Relógios e Presentes**, **Utilidades Domésticas** e **Telefonia**, com o **cartão de crédito** dominando o valor total pago e o volume de transações.

  * **Sazonalidade e Cadência (Página 2):** A receita atinge o pico no **outono**, seguido pelo **inverno**. O comportamento de compra segue um ritmo semanal claro: **segunda-feira** lidera (puxada por **Beleza**), seguida por **terça** (**Relógios e Presentes**), **quarta-feira** (**Cama, Mesa e Banho**), com a **terça** voltando a se destacar em **Esporte e Lazer**.

* **Leitura Contábil / Operacional:** Combinar categorias de maior tíquete/presente com parcelamento sustenta a conversão, enquanto concentrar verba de mídia no outono/inverno e nos picos por dia da semana eleva o retorno sobre o investimento.

* **Recomendação Acionável:** Sincronizar campanhas, CRM e cobertura de estoque dos sellers com a matriz dia-categoria (Beleza na segunda, Relógios/Presentes e Esporte/Lazer na terça, Cama/Mesa/Banho na quarta) antes do outono e do inverno.

### 2. Gravidade Geográfica vs. Fricção Logística

* **Gancho de Negócio:** A receita é fortemente concentrada no eixo Sudeste, evidenciando o dilema clássico do e-commerce brasileiro entre **densidade de vendas** e **economia do frete**.

* **Evidência nos Gráficos:**

  * **Núcleo de Receita:** **São Paulo**, **Rio de Janeiro** e **Minas Gerais** concentram a maior contribuição de receita.

  * **Prazo e Frete:** Dos **~97 mil pedidos**, **95,01%** ficaram dentro do prazo operacional (com **93,23%** de On-Time Delivery no recorte executivo), registrando **2,78 dias** de despacho médio e **8,61 dias** de trânsito médio (**11,4 dias** no total). Rotas do **Norte e Nordeste** acumulam maior razão frete/preço e prazos mais longos.

* **Leitura Contábil / Operacional:** Razão frete/preço elevada pressiona a margem de contribuição em rotas longas, e a conciliação entre fato e views analíticas garante que gargalos de SLA não sejam distorcidos por duplicação (*fan-out*).

* **Recomendação Acionável:** Avaliar estratégias de estoque regionalizado ou subsídio seletivo de frete para Norte/Nordeste em categorias de maior margem (como Relógios e Presentes e Telefonia) para preservar a margem unitária.

### 3. Satisfação do Cliente: Encurtando a Distância para a Meta de 4,5

* **Gancho de Negócio:** Atrasos na entrega funcionam como o principal vetor de desgaste reputacional, convertendo falhas operacionais em queda de nota.

* **Evidência nos Gráficos:** A avaliação média situa-se entre **4,09 e 4,16**, abaixo da meta de **4,5**; atrasos derrubam de forma expressiva a nota média mesmo com percentuais elevados de entrega no prazo.

* **Leitura Contábil / Operacional:** Atuar no tempo de despacho dos sellers (**2,78 dias** em média) tende a ser a alavanca de menor custo para estabilizar avaliações antes de renegociar contratos de transportadoras.

* **Recomendação Acionável:** Monitorar SLAs de expedição por seller, antecipar alertas de prazo em rotas Norte/Nordeste e auditar coortes de atraso para fechar o gap de **~0,34 a 0,41 ponto** rumo à meta de **4,5**.


## 📂 Repository Structure


├── notebooks/          # ETL & auditing notebooks (Python)

├── sql/                # DDL, Star Schema & analytical views (dw_en)

├── dashboard/          # Power BI (.pbix) & custom SVG/theme assets

├── docs/               # Dashboard screenshots & architecture diagrams

├── .gitignore

├── README.md           # English documentation

└── README.pt-br.md     # Portuguese documentation