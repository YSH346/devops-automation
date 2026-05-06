# AI-Driven DevOps Automation Pipeline

A multi-agent collaborative system for automated DevOps configuration generation,
built with Claude Code + Cursor + Cline + Aider.

## Architecture

```
User Request
    │
    ▼
┌─────────────────┐
│  Planner Agent   │  Task decomposition & dependency analysis
│  (Claude Code)   │
└────────┬────────┘
         │ 4 subtasks
    ┌────┼────┬────┐
    ▼    ▼    ▼    ▼
┌────┐┌────┐┌────┐┌────┐
│Ex-A││Ex-B││Ex-C││Ex-C│  Parallel Executor Agents (Cursor + Cline)
└──┬─┘└──┬─┘└──┬─┘└──┬─┘
   │     │     │     │
   └─────┼─────┼─────┘
         ▼
┌─────────────────┐
│ Reviewer Agent   │  Cross-file consistency validation
│    (Aider)       │
└────────┬────────┘
         │ fix if errors
    ┌────▼────┐
    │  PASS?  │─── NO ──→ Executor fix loop
    └────┬────┘
         │ YES
         ▼
┌─────────────────┐
│  Memory Agent    │  Vector store persistence
└─────────────────┘
```

## Key Metrics

| Metric | Value |
|--------|-------|
| Agents per task | 4 (Planner + 3 Executors + Reviewer + Memory) |
| Avg. reasoning rounds | 78 rounds (including fix-retry loops) |
| Token consumption | 150K-300K per complex task |
| Efficiency gain | ~80% reduction in DevOps script writing time |
| Config reuse rate | 70%+ across similar projects (via vector retrieval) |

## Project Structure

```
├── configs/
│   ├── Dockerfile           # Multi-stage Node.js build
│   ├── docker-compose.yml   # 4-service orchestration
│   ├── nginx.conf           # Reverse proxy + LB config
│   └── ci-deploy.yml        # GitHub Actions CI/CD pipeline
├── scripts/
│   ├── backup-db.sh         # PostgreSQL backup with retention
│   └── monitor-logs.sh      # Real-time log anomaly detection
├── mobile-api-gen/
│   ├── user_model.dart      # Flutter data model (fromJson/toJson/copyWith)
│   ├── user_service.dart    # API service layer (retry, timeout, error handling)
│   └── mock_factory.dart    # Mock data factory for testing & UI preview
├── logs/
│   └── agent-workflow-session.log  # Complete agent collaboration log
└── README.md
```

## Tech Stack

- **AI Tools**: Claude Code, Cursor, Cline, Aider
- **Infrastructure**: Docker, Nginx, PostgreSQL, Redis
- **CI/CD**: GitHub Actions (lint → test → scan → build → deploy)
- **Mobile**: Flutter, Dart
- **Agent Framework**: LangChain / custom orchestration
