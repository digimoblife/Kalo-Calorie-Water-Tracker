# 🚀 Phase 1 Documentation Hub — Kalo.

This directory contains the complete technical and product documentation for **Phase 1 (Foundation & Engagement Loop)** of the Kalo. application.

> [!IMPORTANT]
> **Instructions for Autonomous Agents:**
> 1. Read [`00_PRD_FASE_1.md`](./00_PRD_FASE_1.md) first to understand business context, target personas, and scope.
> 2. Read [`03_STRINGS_CONTRACT.md`](./03_STRINGS_CONTRACT.md) to adhere to the strict English-only copy constraint.
> 3. Read [`01_TDD_ROUTING.md`](./01_TDD_ROUTING.md) and [`02_TDD_NOTIFICATIONS.md`](./02_TDD_NOTIFICATIONS.md) for architecture, schemas, and native configs.
> 4. Execute tasks strictly following [`04_EXECUTION_RUNBOOK.md`](./04_EXECUTION_RUNBOOK.md).
> 5. Validate your work against [`05_QA_TEST_PLAN.md`](./05_QA_TEST_PLAN.md) before finishing.

---

## 📚 Document Index

| # | Document | Purpose & Content |
|---|---|---|
| **00** | [**00_PRD_FASE_1.md**](./00_PRD_FASE_1.md) | Product Requirements Document: scope, user flows, notification logic, and acceptance criteria. |
| **01** | [**01_TDD_ROUTING.md**](./01_TDD_ROUTING.md) | Technical Design Document for `go_router`: route hierarchy, auth redirection stream, and audit map of all `Navigator` calls. |
| **02** | [**02_TDD_NOTIFICATIONS.md**](./02_TDD_NOTIFICATIONS.md) | Technical Design Document for Local Notifications: Android native manifest, boot receiver, timezone, and channels. |
| **03** | [**03_STRINGS_CONTRACT.md**](./03_STRINGS_CONTRACT.md) | Strict English-only localization dictionary and copy-paste ready `AppStrings` constants. |
| **04** | [**04_EXECUTION_RUNBOOK.md**](./04_EXECUTION_RUNBOOK.md) | Step-by-step atomic checklist for the agent to implement, verify, and commit changes. |
| **05** | [**05_QA_TEST_PLAN.md**](./05_QA_TEST_PLAN.md) | Manual & automated test matrix covering edge cases, reboot, background, and deep links. |
