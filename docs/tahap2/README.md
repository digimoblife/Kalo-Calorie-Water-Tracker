# 🚀 Phase 2 Documentation Hub — Kalo.

This directory contains the complete technical and product documentation for **Phase 2 (Activity, Body Metrics & Health Connect)** of the Kalo. application.

**Target Release:** v1.4.0  
**Language Standard:** **Strictly English** for all user-facing text (centralized in `AppStrings`)

> [!IMPORTANT]
> **Instructions for Autonomous Agents:**
> 1. Read [`00_PRD_FASE_2.md`](./00_PRD_FASE_2.md) to understand the requirements, formulas, and user journeys.
> 2. Read [`04_STRINGS_CONTRACT.md`](./04_STRINGS_CONTRACT.md) to ensure all copy adheres strictly to the English dictionary.
> 3. Refer to technical design documents:
>    * [`01_TDD_EXERCISE_AND_NET_CALORIES.md`](./01_TDD_EXERCISE_AND_NET_CALORIES.md) for database schema and Net Calorie calculation.
>    * [`02_TDD_WEIGHT_PROGRESS.md`](./02_TDD_WEIGHT_PROGRESS.md) for weight logs and `fl_chart` implementation.
>    * [`03_TDD_HEALTH_CONNECT.md`](./03_TDD_HEALTH_CONNECT.md) for Google Health Connect integration and Android permissions.
> 4. Execute step-by-step following [`05_EXECUTION_RUNBOOK.md`](./05_EXECUTION_RUNBOOK.md).
> 5. Validate work against [`06_QA_TEST_PLAN.md`](./06_QA_TEST_PLAN.md) before finalizing.

---

## 📚 Document Index

| # | Document | Purpose & Content |
|---|---|---|
| **00** | [**00_PRD_FASE_2.md**](./00_PRD_FASE_2.md) | Product Requirements Document: Net Calories, Body Weight Tracker, and Google Health Connect. |
| **01** | [**01_TDD_EXERCISE_AND_NET_CALORIES.md**](./01_TDD_EXERCISE_AND_NET_CALORIES.md) | Technical Design: `exercise_logs` Supabase table, MET calculation formula, dashboard net calorie equation. |
| **02** | [**02_TDD_WEIGHT_PROGRESS.md**](./02_TDD_WEIGHT_PROGRESS.md) | Technical Design: `weight_logs` Supabase table, BMI calculation, and `fl_chart` interactive line graph. |
| **03** | [**03_TDD_HEALTH_CONNECT.md**](./03_TDD_HEALTH_CONNECT.md) | Technical Design: Google Health Connect Android API, permissions, and background sync service for steps/calories/weight. |
| **04** | [**04_STRINGS_CONTRACT.md**](./04_STRINGS_CONTRACT.md) | Centralized English strings dictionary and copy-paste ready code for `AppStrings`. |
| **05** | [**05_EXECUTION_RUNBOOK.md**](./05_EXECUTION_RUNBOOK.md) | Atomic, step-by-step task checklist and terminal commands for agent execution. |
| **06** | [**06_QA_TEST_PLAN.md**](./06_QA_TEST_PLAN.md) | QA test matrix, formulas validation, and Health Connect edge cases. |
