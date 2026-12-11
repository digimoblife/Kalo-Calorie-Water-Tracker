# 🚀 Phase 3 Documentation Hub — Kalo.

This directory contains the complete technical and product documentation for **Phase 3 (OS Integration & Habit Stickiness)** of the Kalo. application.

**Target Release:** v1.5.0  
**Language Standard:** **Strictly English** for all user-facing text (centralized in `AppStrings`)

> [!IMPORTANT]
> **Instructions for Autonomous Agents:**
> 1. Read [`00_PRD_FASE_3.md`](./00_PRD_FASE_3.md) to understand the requirements, widget layouts, and fasting modes.
> 2. Read [`03_STRINGS_CONTRACT.md`](./03_STRINGS_CONTRACT.md) to ensure all copy adheres strictly to the English dictionary.
> 3. Refer to technical design documents:
>    * [`01_TDD_HOME_WIDGET.md`](./01_TDD_HOME_WIDGET.md) for Android AppWidget XML layouts, Kotlin Glances/providers, and `home_widget` package sync.
>    * [`02_TDD_IF_TIMER.md`](./02_TDD_IF_TIMER.md) for Intermittent Fasting logic, timer state machine, and notification triggers.
> 4. Execute step-by-step following [`04_EXECUTION_RUNBOOK.md`](./04_EXECUTION_RUNBOOK.md).
> 5. Validate work against [`05_QA_TEST_PLAN.md`](./05_QA_TEST_PLAN.md) before finalizing.

---

## 📚 Document Index

| # | Document | Purpose & Content |
|---|---|---|
| **00** | [**00_PRD_FASE_3.md**](./00_PRD_FASE_3.md) | Product Requirements Document: Android AppWidget and Intermittent Fasting (IF) Timer. |
| **01** | [**01_TDD_HOME_WIDGET.md**](./01_TDD_HOME_WIDGET.md) | Technical Design: Android AppWidget layouts (2x2 & 4x2), `home_widget` package, background sync on food/water logs, and deep link quick-add shortcut. |
| **02** | [**02_TDD_IF_TIMER.md**](./02_TDD_IF_TIMER.md) | Technical Design: Intermittent Fasting protocols (16:8, 18:6, custom), timer animation, and `NotificationService` integration for eating window open/close alerts. |
| **03** | [**03_STRINGS_CONTRACT.md**](./03_STRINGS_CONTRACT.md) | Centralized English strings dictionary and copy-paste ready code for `AppStrings`. |
| **04** | [**04_EXECUTION_RUNBOOK.md**](./04_EXECUTION_RUNBOOK.md) | Atomic, step-by-step task checklist and terminal commands for agent execution. |
| **05** | [**05_QA_TEST_PLAN.md**](./05_QA_TEST_PLAN.md) | QA test matrix, widget update verification, timer accuracy, and background notification triggers. |
