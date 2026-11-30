# Project Guidelines & Agents for `movies_app`

Welcome to `movies_app`. This project is a cross-platform Flutter application built with Dart adhering to Clean Architecture and MVVM patterns.

## Specialized Subagents Catalogue

The following specialized subagents are configured for this codebase. Delegate tasks to the appropriate subagent based on the domain of work:

### 1. `flutter_developer`
- **Role**: Senior Flutter & Dart Generalist Engineer for `movies_app`.
- **Definition Path**: [flutter_developer.md](file:///d:/Flutter%20Projects/movies_app/.agents/agents/flutter_developer.md)
- **When to Invoke / Delegate**:
  - End-to-end feature development following Clean Architecture (Data, Domain, Presentation).
  - Building screens, wiring Cubits, and coordinating across layers.
  - Implementing feature flows from specification documents (`FEATURE_TEMPLATE.md`).

### 2. `api_specialist`
- **Role**: Network, API & Data Layer Architect.
- **Definition Path**: [api_specialist.md](file:///d:/Flutter%20Projects/movies_app/.agents/agents/api_specialist.md)
- **When to Invoke / Delegate**:
  - Integrating Movie APIs (YTS API, TMDB) and Firebase authentication/data services.
  - Configuring Dio client, interceptors (Auth, Refresh, Logger), and Retrofit interfaces.
  - Implementing the `ApiResult<T>` sealed data envelope and `_safeCall` error parsing.
  - Writing DTOs and implementing the isolated Two-Extension mapper pattern (`Dto.toEntity()` / `List<Dto>.toEntitiesList()`).
  - Handling HTTP caching, pagination, and request deduplication.

### 3. `ui_specialist`
- **Role**: UI, Design System, Motion & Component Architect.
- **Definition Path**: [ui_specialist.md](file:///d:/Flutter%20Projects/movies_app/.agents/agents/ui_specialist.md)
- **When to Invoke / Delegate**:
  - Translating Figma designs into responsive Material 3 Flutter widgets and screens.
  - Creating and maintaining shared primitives in the [Component Catalogue](file:///d:/Flutter%20Projects/movies_app/docs/04-theme-and-ui-components.md).
  - Implementing content-mirroring shimmer skeletons for loading states.
  - Designing responsive layouts across mobile, tablet, and desktop form factors.
  - Enforcing directional layouts for RTL (Arabic) and LTR (English) localization.

### 4. `test_engineer`
- **Role**: Quality Assurance & Test Automation Specialist.
- **Definition Path**: [test_engineer.md](file:///d:/Flutter%20Projects/movies_app/.agents/agents/test_engineer.md)
- **When to Invoke / Delegate**:
  - Writing unit tests for business logic, UseCases, and Repositories.
  - Writing state-transition tests for Cubits using `bloc_test`.
  - Setting up mock data and service mocks with `mocktail`.
  - Creating component-level widget tests and verifying accessibility guidelines (`meetsGuideline`).
  - Auditing test coverage towards the project's ≥ 70% threshold.

### 5. `code_reviewer`
- **Role**: Security & Quality Gate Auditor.
- **Definition Path**: [code_reviewer.md](file:///d:/Flutter%20Projects/movies_app/.agents/agents/code_reviewer.md)
- **When to Invoke / Delegate**:
  - Reviewing pull requests, local changes, and git diffs before merging.
  - Enforcing zero-hardcoded-secrets and secure storage compliance.
  - Validating Conventional Commit formats and commit hygiene.
  - Checking file length boundaries (≤ 400 lines) and verifying static analysis (`flutter analyze`).
  - Verifying post-task documentation updates in `docs/`.

---

## Architectural Contracts & Guides
- **Feature Generation Contract**: [docs/FEATURE_TEMPLATE.md](file:///d:/Flutter%20Projects/movies_app/docs/FEATURE_TEMPLATE.md)
- **Shared UI Catalogue**: [docs/04-theme-and-ui-components.md](file:///d:/Flutter%20Projects/movies_app/docs/04-theme-and-ui-components.md)

## Core Code Standards
- **Dart Version**: Modern Dart 3+ with sound null safety, pattern matching, and sealed classes.
- **State Management**: BLoC / Cubit only (Provider is strictly disallowed).
- **Constructors**: Prefer `const` constructors aggressively on widgets.
- **Decoupling**: Presentation, business logic (Domain), and Data layers must remain strictly decoupled.
