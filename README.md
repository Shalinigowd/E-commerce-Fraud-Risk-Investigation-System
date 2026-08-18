# E-Commerce Investigation & Risk Detection System

## 📌 Project Overview

An end-to-end e-commerce investigation and risk analysis system built using
PostgreSQL, SQL, Power BI, and DAX.

The project analyzes 99K+ e-commerce orders and identifies operational
anomalies using rule-based investigation logic. Cases are prioritized using
risk scores and categorized for investigation, escalation, root-cause
analysis, and SLA monitoring.

> Note: The Olist dataset does not contain confirmed fraud labels.
> Therefore, this project focuses on risk/anomaly detection and investigation
> prioritization rather than claiming confirmed fraud detection.

---

## 🎯 Business Problem

E-commerce platforms process thousands of orders involving customers,
sellers, payments, shipping, and delivery operations.

Manual identification of unusual cases can be difficult and time-consuming.

This project addresses the problem by building a structured investigation
workflow that can:

- Identify anomalous transactions
- Prioritize investigation cases
- Assign risk levels
- Identify potential root causes
- Track escalations
- Monitor investigation SLA and TAT
- Provide actionable dashboards

---

## 🛠️ Technology Stack

- PostgreSQL
- SQL
- Power BI
- DAX
- Python
- Pandas
- Data Analysis
- Root Cause Analysis
- Risk Scoring
- SLA/TAT Analysis

---

## 📊 Dataset

Brazilian E-Commerce Public Dataset by Olist.

Approximately:

- 99K+ orders
- 112K+ order items
- 103K+ payment records
- 99K+ customers
- 3K+ sellers
- 32K+ products

---

## 🔄 Project Workflow

Raw Olist Data
       ↓
Data Cleaning & Validation
       ↓
PostgreSQL Database
       ↓
SQL Investigation
       ↓
Risk Indicators
       ↓
Risk Scoring
       ↓
Investigation Cases
       ↓
Root Cause Analysis
       ↓
Escalation
       ↓
SLA/TAT Monitoring
       ↓
Power BI Dashboard

---

## 🔎 Risk Indicators

The investigation framework considers multiple signals:

- High freight percentage
- Delivery delays
- High customer order frequency
- Poor review patterns
- Multiple payment records
- Operational anomalies

Cases are classified as:

| Risk Level | Score |
|------------|-------|
| Low | 0–30 |
| Medium | 31–60 |
| High | 61–100 |

---

## 📈 Power BI Dashboard

The dashboard contains five analytical pages:

### 1. Investigation Executive Overview
- Total investigation cases
- High-risk cases
- Escalated cases
- Resolved cases
- SLA compliance
- Risk distribution
- Root-cause overview

### 2. Risk Analysis
- Risk score distribution
- Risk levels
- Risk by root cause
- High-risk cases

### 3. Investigation Queue
- Case ID
- Risk score
- Priority
- Risk reason
- Investigation status
- Escalation status
- SLA status

### 4. Root Cause Analysis
- Root-cause distribution
- Operational issues
- Seller-level investigation
- Risk concentration

### 5. SLA & Operations
- Average TAT
- SLA breaches
- SLA compliance
- Investigation backlog
- Escalation rate

---

## 💡 Key Business Insights

The project demonstrates how transactional and operational data can be
converted into an investigation workflow.

Key outcomes include:

- Prioritization of high-risk cases
- Identification of recurring operational issues
- Root-cause categorization
- Investigation escalation
- SLA/TAT monitoring
- Data-driven operational decision-making

---

## 👩‍💻 Author

Shalini M

BE – Computer Science & Business Systems
