# TaskForge

**▶ [Live site](https://ctrlaltdevelop.github.io/taskforge/)** — explore every feature in 3D.

[![CI](https://github.com/CtrlAltDevelop/taskforge/actions/workflows/ci.yml/badge.svg)](https://github.com/CtrlAltDevelop/taskforge/actions/workflows/ci.yml)
[![Release](https://github.com/CtrlAltDevelop/taskforge/actions/workflows/release.yml/badge.svg)](https://github.com/CtrlAltDevelop/taskforge/actions/workflows/release.yml)
[![Pages](https://github.com/CtrlAltDevelop/taskforge/actions/workflows/pages.yml/badge.svg)](https://github.com/CtrlAltDevelop/taskforge/actions/workflows/pages.yml)
[![GitHub release](https://img.shields.io/github/v/release/CtrlAltDevelop/taskforge)](https://github.com/CtrlAltDevelop/taskforge/releases)
[![License: AGPL-3.0](https://img.shields.io/badge/license-AGPL--3.0-blue.svg)](LICENSE)
[![Python](https://img.shields.io/badge/Python-%E2%89%A53.12-3776AB?logo=python&logoColor=white)](https://www.python.org/)
[![Django](https://img.shields.io/badge/Django-6.1%2B-092E20?logo=django&logoColor=white)](https://www.djangoproject.com/)
[![Flutter](https://img.shields.io/badge/Flutter-app-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-%5E3.14-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![gRPC](https://img.shields.io/badge/gRPC-protobuf-244C5A?logo=grpc&logoColor=white)](https://grpc.io/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16-4169E1?logo=postgresql&logoColor=white)](https://www.postgresql.org/)
[![Redis](https://img.shields.io/badge/Redis-7-DC382D?logo=redis&logoColor=white)](https://redis.io/)
[![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?logo=docker&logoColor=white)](https://docs.docker.com/compose/)
[![Live demo](https://img.shields.io/badge/demo-live-brightgreen)](https://ctrlaltdevelop.github.io/taskforge/)
[![Last commit](https://img.shields.io/github/last-commit/CtrlAltDevelop/taskforge)](https://github.com/CtrlAltDevelop/taskforge/commits)

A free, self-hostable alternative to **Jira** and **ClickUp** — no paywalled basics,
fast, offline-capable, and consistent on web, mobile and desktop.

- **Client:** Flutter (web, mobile, desktop)
- **Backend:** Django Ninja (REST) + gRPC (typed data/streaming) + WebSocket (realtime)

## Start here

1. [docs/00-vision-and-gaps.md](docs/00-vision-and-gaps.md) — what Jira/ClickUp get wrong and how we fix it
2. [docs/01-architecture.md](docs/01-architecture.md) — how the three transports fit together
3. [docs/02-roadmap.md](docs/02-roadmap.md) — ordered list of phases
4. [docs/phases/](docs/phases/) — one document per phase, one feature each
5. [docs/04-jira-clickup-parity-audit.md](docs/04-jira-clickup-parity-audit.md) — current Jira/ClickUp coverage, remaining gaps and proposed next phases

## Features

One feature per phase, documented in [docs/phases/](docs/phases/): workspaces, members and roles, projects, tasks
with subtasks, dependencies and custom fields; list, board, calendar and timeline views; filters (TFQL) and global
search; realtime sync; comments, attachments and notifications; time tracking, sprints, docs, automations,
dashboards and an audit log; recurring tasks, import/export (Jira, ClickUp, CSV) and offline mode. See the
[roadmap](docs/02-roadmap.md) for the status of each phase.

## Quick start

Needs Flutter, Python 3.12+ and, for the gRPC contracts, `brew install protobuf buf` and
`dart pub global activate protoc_plugin 25.1.0`.

```bash
make setup      # backend venv + dependencies + .env, flutter pub get
make run-lite   # no Docker: migrate, then REST (:8010) + gRPC (:50051) on SQLite
make macos      # the Flutter app as a macOS desktop app (another terminal)
```

`make dev` starts Postgres, Redis and Envoy in Docker for the full stack, `make web` runs the web app in Chrome.
All commands, ports and notes are in [AGENTS.md](AGENTS.md#commands).

## Project structure

```
app/       Flutter client (web, Android, iOS, macOS, Windows, Linux)
backend/   Django Ninja REST + gRPC + WebSocket
deploy/    Docker Compose and Envoy for development and production
landing/   the public website
docs/      vision, architecture, roadmap and one document per phase
```

## Development

```bash
make check   # ruff, mypy, Django/migration/proto checks, dart format, flutter analyze
make test    # pytest with coverage, flutter test --coverage
```

## Screenshots

Captured from the running web app against a seeded demo workspace (`make seed`; demo data only).

| Home | List |
|------|------|
| ![Home](docs/screenshots/home-light.png) | ![List](docs/screenshots/list-light.png) |
| **Board** | **Task** |
| ![Board](docs/screenshots/board-light.png) | ![Task with comment](docs/screenshots/task-modal-light.png) |
| **Dark mode** | **Persian (right to left)** |
| ![Board, dark](docs/screenshots/board-dark.png) | ![Board, Persian](docs/screenshots/board-fa-rtl.png) |

### macOS

The desktop app (`make macos`) on the same demo workspace, over native gRPC.

| Home | List | Board |
|------|------|-------|
| ![Home on macOS](docs/screenshots/macos-home.png) | ![List on macOS](docs/screenshots/macos-list.png) | ![Board on macOS](docs/screenshots/macos-board.png) |

### iOS

The same seeded workspace in the iOS Simulator (iPhone 18 Pro Max), over native gRPC.

| Home | List | Board |
|------|------|-------|
| ![Home on iOS](docs/screenshots/ios-home.png) | ![List on iOS](docs/screenshots/ios-project.png) | ![Board on iOS](docs/screenshots/ios-board.png) |

### iPad

The same seeded workspace on an iPad Pro 13-inch in the Simulator, over native gRPC.

| | | |
|---|---|---|
| ![Home on iPad](docs/screenshots/ipad-home.png) | ![List on iPad](docs/screenshots/ipad-list.png) | ![Board on iPad](docs/screenshots/ipad-board.png) |
| ![Task and chat on iPad](docs/screenshots/ipad-task.png) | ![Calendar on iPad](docs/screenshots/ipad-calendar.png) | ![Timeline on iPad](docs/screenshots/ipad-timeline.png) |
| ![Sprints on iPad](docs/screenshots/ipad-sprints.png) | ![Dashboards on iPad](docs/screenshots/ipad-dashboards.png) | ![Chat on iPad](docs/screenshots/ipad-chat.png) |
| ![Inbox on iPad](docs/screenshots/ipad-inbox.png) | ![My work on iPad](docs/screenshots/ipad-my-work.png) |  |

Status: **phases 00–49 (plus 13b) are documented as implemented; verification and deferred work remain.** This is not full Jira/ClickUp parity. See the [roadmap](docs/02-roadmap.md) and [parity audit](docs/04-jira-clickup-parity-audit.md) for the current scope and proposed expansion, and [AGENTS.md](AGENTS.md#commands) to run it.

## Licence

[GNU AGPL-3.0](LICENSE). You may use, modify and self-host TaskForge freely; if you run a modified
version as a network service, you must offer its source to your users. See also
[CONTRIBUTING.md](CONTRIBUTING.md) and [SECURITY.md](SECURITY.md).
