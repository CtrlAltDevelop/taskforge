# 04 — Jira and ClickUp parity audit

**Reviewed:** 2026-12-02. **Repository baseline:** `086651e`, branch `develop`.
**Status:** planning review; proposed additions, not implemented features.

## Decision summary

The existing roadmap provides a substantial foundation. It does **not** yet
specify full Jira or ClickUp parity. Finishing phases 00–49 is a milestone for
the original scope, not evidence that either competitor has been reproduced.

The most consequential gaps are typed work items and epics, organization
hierarchy, teams and granular access, releases, shared/calculated fields,
cross-project planning, advanced reporting, integrations, collaborative editing,
whiteboards and AI. Existing implementations also have unfinished verification
and explicitly deferred behavior.

Keep the existing implementation. Extend its models and services one feature at
a time. In particular, do not build another task, board, calendar, chat, workflow,
authentication or notification system under a new name.

## What “all features” means for this review

The requested target is the union of the documented native capabilities of
**Jira Cloud, including Premium/Enterprise, and ClickUp across its plans**.
Enterprise and AI capabilities belong in the target even when they require
optional deployment components. A feature being paid in a competing product is
not a reason to exclude it from TaskForge.

Separate three other surfaces explicitly:

- **Related Atlassian products:** Jira Service Management and Jira Product
  Discovery have their own expansion tracks below. Confluence, Loom, Guard and
  Jira Align are not synonyms for Jira. Some relevant capabilities overlap, but
  reproducing their entire products requires separate inventories.
- **Ecosystem:** a webhook is infrastructure for a connector, not a delivered
  GitHub/Slack/Google Calendar integration. Each provider needs its own supported
  operations, permissions, failure handling and verification.
- **Commercial/operational offerings:** reproducing ClickUp subscriptions,
  credit sales, paid support, training contracts or a vendor's contractual
  uptime/compliance promises is not application feature parity. These exclusions
  are deliberate. Self-hosted deployment location is not itself certification.

Beta, Labs, deprecated and legacy entries must retain those labels. A marketing
entry is not automatically a generally available feature or an independent unit
of engineering work. Prefer the supported replacement for obsolete behavior;
record an explicit compatibility decision for customers migrating legacy data.

**Limit of this audit:** this is a source-backed review of capability families,
with targeted code inspection. It is not an item-by-item certification of every
competitor entry, an executed application test pass, or an implementation-ready
specification for every gap. No parity percentage is justified by this review.

## Evidence and current coverage

Reviewed the roadmap, vision, architecture, phase template and the feature,
scope, acceptance and dependency sections across **51 phase documents**
(00–49 plus 13b). Read implementation notes where they affect the findings and
spot-checked the following actual models and capability registries:

| Repository evidence | What it establishes; what it does not establish |
|---|---|
| `backend/src/infrastructure/tasks/models.py` | Tasks have a single home project, multiple assignees, parent trees, estimates and a sprint. This is not a work-type/epic/release model. |
| `backend/src/infrastructure/projects/models.py` | Workspace → project organization with open/private membership; no Space/Folder/List hierarchy in this model. |
| `backend/src/infrastructure/workspaces/models.py` and `workspaces/access.py` | Workspace roles and permission decisions exist. A workspace role is not a project-specific role, guest grant or task security level. |
| `backend/src/infrastructure/customfields/models.py` | Nine scalar/value field types, project-owned definitions and indexed values; no formula/rollup type in the registry. `hidden_views` is presentation, not a field access-control boundary. |
| `backend/src/infrastructure/workflows/models.py` | One workflow per project; transitions have role, assignee and completed-subtask conditions. Shared per-type schemes and arbitrary validators are further work. |
| `backend/src/infrastructure/sprints/models.py` | Database constraint `sprint_one_active_per_project`; parallel team sprints require a deliberate scope change. |
| `backend/src/infrastructure/savedviews/models.py` | Project-owned personal/shared views and pinned tabs. Shared views do not imply required/protected/public views or a workspace-wide board. |
| `backend/src/infrastructure/dashboards/config.py` | Eight widget kinds including goals, and five measures. The roadmap's original seven-widget description predates the goals extension. |
| `backend/src/infrastructure/forms/spec.py` and phase 33 | Intake exists; branching forms are explicitly outside the original scope. |
| `backend/src/infrastructure/automations/spec.py` and phase 24 | Six triggers/seven actions and a rule engine exist; multi-project and general scheduled rules were excluded. |
| Phases 23, 30 and 43 | Docs exist without simultaneous co-editing; native offline exists while web remains online-only; chat exists without its full attachments/search/calls surface. |
| Phases 29 and 41 | File and ClickUp API imports exist; some values/checklists become description text and remote attachment binaries are not imported. This is not lossless migration. |
| Phases 37–40 | OIDC, TOTP, DPoP and named sessions exist. SAML was deliberately excluded; SCIM and passkeys are not enabled TaskForge features merely because a starter might contain related code. |

These are structural findings, not proof that every request path or screen
behaves correctly. An unsuccessful symbol search alone is not evidence that a
capability is absent from every possible extension.

### Verification debt before expansion

The acceptance sections contain **49 unchecked criteria in 12 documents**:

| Phase | Unchecked criteria |
|---|---:|
| 00 | 6 |
| 02 | 1 |
| 05 | 3 |
| 09 | 4 |
| 19 | 4 |
| 20 | 4 |
| 21 | 4 |
| 22 | 4 |
| 23 | 4 |
| 24 | 4 |
| 47 | 8 |
| 49 | 3 |
| **Total** | **49** |

This is a documentation count, **not 49 confirmed defects**. Some checklists may
be stale; some notes describe fake/in-process checks instead of the promised
device, PostgreSQL or real-network measurement. Reconcile each with evidence
before changing a checkbox or declaring the phase DONE.

Close these existing gates in their original phases, rather than bundling
unrelated fixes into a new “finish everything” phase:

1. Run the relevant PostgreSQL paths: concurrency/constraints, search/trigram
   behavior, timeouts, audit protection, migrations and large-workspace queries.
2. Verify real two-client sync/reconnect, offline replay/conflicts, push-token
   registration and notification delivery; complete the missing desktop timer
   indicator. Server-side push delivery is not device registration.
3. Complete the documented browser/device integration flows, Windows/Linux runs,
   release-mode performance measurements, screen-reader/keyboard checks and
   native review of the later fa/ar/ps translations.
4. Inspect background execution before adding scheduled automation/connectors.
   Phase 38 adds worker/beat processes, while earlier notes describe in-process
   queues and `make tick`. Verify which handlers are durable, how jobs survive a
   restart, and how failures are retried; do not infer durability from a running
   worker. Keep this work in the owning feature/release phases.

## ClickUp capability-family coverage register

Source **C1** is the fetched official feature catalog. Its category counts sum
to **883 entries in 52 categories** on the review date. This is a catalog-entry
count, not 883 distinct requirements or 883 missing features: it includes
overlaps, commercial services, provider adapters, legacy entries and beta items.
The counts below make the review surface explicit; they are not a completion
denominator.

**Foundation** means a corresponding implementation is documented, with the
verification limits above. **Partial** means important native behavior remains.
**Gap** means no corresponding delivered TaskForge capability was found in the
reviewed phase/model surface. **Excluded** is an explicit product-scope choice.
None of these labels means “tested in this audit.”

| Official category | Entries | TaskForge baseline | Remaining surface / backlog IDs |
|---|---:|---|---|
| Permissions | 25 | Partial: 04/05/23 | Project/item/field grants, guests, public links, access requests; B04–B08, B10, B29 |
| Authentication | 16 | Partial: 01/37/39/40 | SAML, organization policies, public-content auth; B08, B81–B83; SMS policy decision in long tail |
| Billing & Plans | 19 | Excluded | No competitor-style subscriptions, upsells or paid support program |
| User Management | 27 | Partial: 02–04/37 | Teams, limited guests, SCIM, directory, branding; B04, B07, B68, B81, B85 |
| AI Platform | 72 | Gap | Assistant, writing, agents, tools, artifacts, research, governance; B87–B95 and AI long tail |
| AI Fields | 14 | Gap | Generated fields and suggested task properties; B89 |
| Brain MAX | 10 | Gap | Cross-app capture/dictation, assistant entry points; B80, B87, B92; standalone-app decisions in long tail |
| AI Meetings | 13 | Gap | Recording consent, transcript/summary/action extraction, retention; B65, B91, B84 |
| Chat | 22 | Partial: 17/42/43 | Files, search, follow-ups, posts, scheduled/forwarded messages; B56–B60 |
| Inbox & Notifications | 12 | Partial: 19 | Real push setup/delivery, focus mode, email replies; existing gate, B61, B68 |
| Reminders | 3 | Gap | Independent personal/delegated/recurring reminders; B24 |
| Meetings | 4 | Gap | Meetings hub, upcoming events, linked notes and actions; B65 |
| SyncUps | 8 | Gap | Calls, screen sharing/annotation, recordings; B64; call-control variants in long tail |
| Dashboard Cards | 50 | Partial: 26/34 | Historical/portfolio/content cards and corresponding drill-down; B39–B41, B45 |
| Dashboards | 13 | Partial: 26 | Scheduled/PDF reports, granular sharing, hub/context placement; B08, B44–B45 |
| Time Tracking Cards | 6 | Partial: 21/26 | Billable and remaining-effort reports, approvals; B42–B45 |
| Custom Fields | 43 | Partial: 10 | Shared definitions, field ACLs, formulas, relationships, rollups and extra types; B09–B14 |
| Statuses | 4 | Foundation: 07/12/35 | Cross-location/per-type schemes and templates beyond a project copy; B16, B54 |
| Tags & Relationships | 6 | Partial: 09/23 | First-class shared tags and configurable relationship fields; B12, B26 |
| Time Estimates | 4 | Partial: 21/22/36 | Assignee allocation, parent rollups and explicit time-in-status reporting; B27, B39 |
| Onboarding | 4 | Foundation: 01/48 | Verification/tour details need acceptance checks; subscription-related entries excluded |
| Home | 11 | Partial: 45/48 | Reminders, private personal list, priorities, meetings and assigned comments; B23–B24, B65–B67 |
| My Work | 2 | Partial: 48 | Ordered personal priorities, sharing and profile placement; B67 |
| Extensions | 8 | Gap | Browser/email capture, screenshots and extension timer; B78 |
| Imports | 16 | Partial: 29/41 | Lossless native imports, document import, other source adapters; B53, B74–B75 and connector long tail |
| Bidirectional Syncs | 8 | Gap | Provider-specific two-way mapping/conflict handling; B76 and connector long tail |
| Native Integrations | 115 | Partial: 32 plumbing | App authorization, native connectors and MCP; B70–B77 and connector long tail |
| Attachments & Media | 18 | Partial: 18 | Version history, proofing, clips/transcripts, office previews; B62–B63, B69, B91 |
| Docs | 16 | Partial: 23 | Co-editing, trusted wiki lifecycle, notes, publishing, sheets/export; B08, B48–B53, B66, B86 |
| Forms | 11 | Partial: 33 | Nested conditions, hidden prefills, authenticated response policy and layouts; B55 |
| Whiteboards | 7 | Gap | Shared canvas, live task/doc nodes, permissions and templates; B33, B54 |
| Profile | 2 | Partial: 03 | Rich profiles and expiring availability/focus status; B68 |
| Pulse & Analytics | 6 | Partial: 16 presence | Team directory/org chart and privacy-controlled activity overview; B68, B31 |
| Backend Services | 3 | Partial: 30/40 | Idle/max-session policy and login notices; B83; web-offline decision in long tail |
| Data Platform | 7 | Partial: 02/05/06/27/29/38 | Content retention/deletion, consistent archive/trash, deployment policy evidence; B84 and long tail |
| Rich Text Editor | 12 | Partial: 06/17/23 | Shared WYSIWYG experience, co-editing, inline review, synced blocks, embeds/math; B46–B52 |
| Frontend Platform | 10 | Foundation: 25/31/44–49 | Natural-language dates, custom themes and feedback/experiment policy; long tail |
| Desktop App | 8 | Partial: 00/38/39 | Global capture, tray, system shortcuts and update verification; B80; launcher/clipboard decisions in long tail |
| Mobile | 8 | Partial: 00/30/38/39/49 | Widgets, OS share/intents, voice/watch support, native runtime checks; B79 and long tail |
| Automations | 35 | Partial: 24/28 | Scheduled/cross-project/branching/inbound/integration rules; B70 and automation expansion below |
| Goals | 6 | Foundation: 34 | Currency targets, goal sharing variants and public API completeness; B14, B70; time-driven risk gate below |
| Hierarchy | 18 | Partial: 02/05/45 | Space/Folder/List semantics, ownership, inherited settings and APIs; B03, B70 |
| Project Management | 5 | Foundation: 05/13/15/35/36 | Consistent calendars, duration/parent dates and natural-language entry; B35–B38 and long tail |
| Sprints | 9 | Partial: 22 | Parallel/team series, sprint automation and effort rollups; B02, B27, B40 and sprint expansion below |
| Tasks | 40 | Partial: 06–10/17/47 | Types, move/merge, checklists, multi-list membership, private tasks, email and publishing; B01–B08, B20–B25, B61 |
| Templates | 14 | Partial: 35 | Docs/views/checklists/whiteboards/location templates and public restrictions; B08, B54 |
| Search | 19 | Partial: 20/25 | Chat/media coverage, attachment content, connected and AI search; B57, B77, B87 |
| Calendar | 9 | Partial: 13/13b/28 | Provider calendars, meeting agenda, planner/time blocks, public calendar; B08, B35, B73 |
| Scheduling | 7 | Partial: 15/36 | Unified calendar semantics, detailed effort allocation and resource-aware planning; B27, B35–B38 |
| Time Tracking | 10 | Partial: 21 | Approval/lock cycle, taskless entries, tags and richer reporting; B42–B43 |
| Task Views | 39 | Partial: 11–15/36/46 | Workspace views, team/activity/mind-map/map/whiteboard, baselines and hour scale; B28–B38 |
| View Infrastructure | 29 | Partial: 11/14/45/46 | Required/protected/default/linkable views, calculations, public/print/export variants; B08, B29–B30, B44, B52 |

## Jira coverage register

Jira has overlapping names and additional software-delivery semantics. Do not
count a similarly named ClickUp-style feature as equivalent without checking its
behavior. Source keys point to the official references at the end.

| Jira capability family | Current finding | Proposed addition / source |
|---|---|---|
| Work types and schemes | Task exists; Bug/Story/Epic are not modeled as types | B01; J2, J3 |
| Epic and above-epic hierarchy | Arbitrary subtasks are useful but not typed delivery hierarchy | B02; J3 |
| Project roles and permission schemes | Workspace RBAC/private membership exist; delegated project policy differs | B04–B07; J4 |
| Work-item security and restricted comments | No demonstrated task-level security scheme in the reviewed task/project models | B06; J4, J5 |
| Field contexts, screens and per-type layouts | Project field definitions exist; configurable contexts/screens do not follow from that | B09, B15; J6 |
| Workflow schemes, validators and transition actions | One project workflow with limited conditions | B16–B18; J6, J7 |
| Reporter, resolution, reopen and original/remaining effort semantics | Creator, done category and one estimate are not a full equivalent | B19, B27, B43; J6, J8 |
| Components and ownership/default assignment | No component capability found in the reviewed model/phase surface | Separate component phase described after B19; J9 |
| Versions, fix/affected version and release hub | Deployment release tooling in 38 is not a project's product-release feature | B21; J10 |
| Backlogs, ranking, boards and sprints | Core exists; multi-project boards and parallel sprints are gaps | B28; sprint expansion; J11 |
| Saved searches and history-aware JQL-style queries | TFQL exists, but full JQL behavior is not claimed | B28; query expansion below; J12 |
| Reports | Burndown/velocity and generic charts exist; CFD/control/burnup/epic/version reports are distinct | B39–B41; J13 |
| Plans, dependencies, program planning, scenarios and capacity | Timeline/workload exist at smaller scope; not a Plans substitute yet | B36–B38; J14–J16 |
| Code/PR/build/deployment/security context | No native connector implied by public webhooks | B71–B72; J17, J18 |
| Notifications, filters and subscriptions | Personal event preferences exist; project recipient schemes/filter subscriptions need work | B44; J12, J19 |
| Automation scope and orchestration | Basic project rules exist | Automation expansion below; J1 |
| Enterprise administration and AI | OIDC/audit exist; not complete enterprise or Rovo parity | B81–B95; J1, J20 |

## Backlog of proposed capabilities

**B IDs are audit references, not reserved phase numbers.** These are proposed
deliverables. Before starting one, promote exactly one user-visible feature into
a complete `docs/phases/phase-NN-*.md` using `03-phase-template.md`. Split adapter
families and independent subfeatures where indicated. No empty phase files or
placeholder acceptance checklists are being presented as completed planning.

The “earlier work” column is a dependency hint, not permission to skip the normal
contract-first, tests-first and workspace-isolation rules. Effort estimates for
the first ten recommendations follow separately.

### Work model, access and fields

| ID | Deliverable | Minimum evidence for completion | Earlier work |
|---|---|---|---|
| B01 | Custom work-item types | Task/Bug/Story/Epic defaults plus custom types; migration preserves old tasks; types work in creation, filters, imports and API | 06/10/14/29 |
| B02 | Typed epic/initiative hierarchy | Configurable levels and allowed parent types, cross-project delivery links, progress without double counting, invalid/cyclic moves rejected | B01, 08/09 |
| B03 | Workspace location hierarchy | Space/Folder/List organization with explicit mapping to existing Projects; stable task keys, inherited settings and safe moves | 02/05/45 |
| B04 | Teams/user groups | Manage groups once; grant/revoke membership-driven access and mention groups without expanding hidden users | 03/04/17 |
| B05 | Project-specific role/permission schemes | Same person can manage project A and only view B; inherited policy and denial reasons agree on every transport | B04, 04/05 |
| B06 | Item-level access policies | Private tasks/restricted comments, access-request flow, count/search/export/event redaction and immediate offline/sync invalidation | B05, 16/20/27/30 |
| B07 | Guests and limited collaborators | Share a chosen location/item without exposing open projects or member directory; removal revokes every entry point | B05/B06, 03 |
| B08 | Controlled public publishing | Explicit published fields/scope for tasks/docs/views; expiring/revocable links, public-sharing inventory, optional viewer auth | B06/B07, 23/32 |
| B09 | Shared custom-field catalog | Reuse one field across projects with contexts and safe option/value migration; manager can detect/merge duplicates | 10, B03 |
| B10 | Field-level read/edit permissions | Sensitive values are omitted from payloads, aggregates, history, notifications, search and exports, not merely hidden in a widget | B05/B09 |
| B11 | Formula fields | Typed, bounded formula interpreter; visible errors; deterministic filtering/sorting/recalculation; no arbitrary code execution | B09/B10 |
| B12 | Configurable relationship fields | Select allowed target types/locations, enforce access on both ends, preserve stable links on move/delete | B01/B06/B09, 09 |
| B13 | Relationship rollups | Aggregate only permitted linked records, no cycles or double counts, explicit stale/recomputed state | B10–B12 |
| B14 | Remaining custom-field types | Specify email/phone/location/rating/manual progress/voting/signature/file/button behavior as separate field-type slices before implementation | 10, B10/B12 |
| B15 | Per-type field layouts/screens | Configure create/edit/view/transition fields; required validation also holds via API/import/automation | B01/B09, 07 |
| B16 | Shared per-type workflow schemes | Map types to versioned workflows; preview affected work and publish with explicit status migration | B01, 07/B05 |
| B17 | Transition validators | Required/changed fields, dates, parent/subtask rules and permission conditions have identical server enforcement | B15/B16 |
| B18 | Approval steps | Named approvers, quorum/rejection/delegation and auditable transitions; a rejected/raced approval cannot advance work | B05/B16/B17, 19/27 |
| B19 | Resolution/reporting semantics | Separate reporter, resolution and resolved timestamps; reopen clears/changes resolution predictably; historical reports retain past meaning | B01, 07/27 |

Transition post-functions must be specified as a separate follow-up to B17:
atomic field/assignment changes and after-commit effects should reuse automation
actions with a defined failure model. **Components with owners/default assignees
are another distinct follow-up** (05/06, J9); they are not B19's resolution data.
Both must receive their own phase when the software-delivery wave is promoted.

### Daily task work and views

| ID | Deliverable | Minimum evidence for completion | Earlier work |
|---|---|---|---|
| B20 | Move work between projects | Explicit field/status/type/parent mapping, atomic subtree handling, old-key redirects and no stale permission leaks | B01/B06/B09, 08/09 |
| B21 | Product versions/releases | Plan/release/archive versions, fix/affected versions, remaining work and release notes; kept separate from deploying TaskForge itself | B01/B19, 27 |
| B22 | Merge duplicate tasks | Pick survivor, preserve comments/files/history and links, prevent self/cyclic relations, provide audit/redirect | B20, 17/18/27 |
| B23 | Task checklists | Assignable/reorderable/nestable lightweight items with completion guards, templates and API/import representation | 06/17/35 |
| B24 | Personal/delegated reminders | Reminder without a task, recurrence, timezone-safe snooze/delivery and permission-aware delegation | 19/28 |
| B25 | Assigned comments/action items | Assign, resolve and reopen a comment; personal queue and completion warning reflect its state | 17/19/48 |
| B26 | Shared tags | Manage tags independent of a particular project's custom field; rename/merge and filter without rewriting descriptions | 10/14 |
| B27 | Detailed effort allocation | Per-assignee estimates/points, explicit parent totals and calendar-aware workload; totals never count a subtree twice | 08/21/22/36 |
| B28 | Workspace/selected-project views | List/board/timeline over visible projects using a compatible field/status catalog, stable pagination and per-viewer totals | B06/B09, 11–15 |
| B29 | Governed saved views | Default/required/protected views, separate view-edit grants and linked views; configuration grants never grant data access | B05, 11/14/46 |
| B30 | Spreadsheet interactions | Cell/range copy-paste, fill, bulk validation and column calculations on the existing virtualized table | 11, B09/B11 |
| B31 | Team view | Person/team boxes with assigned/completed work and capacity, preserving workload privacy | B04/B27, 36 |
| B32 | Workspace activity view | User-facing location/filter activity feed from existing history, with hidden-value redaction and cursor paging | B06/B10/B28, 27 |
| B33 | Whiteboard | Collaborative canvas with sticky notes, connectors and live task/doc nodes; view/edit grants, export and keyboard alternative | 16/23/B06 |
| B34 | Mind-map view | Task-tree and free-idea modes, convert idea to task, accessible list equivalent and permission-safe export | 08/B28 |
| B35 | Personal planner/time blocking | Meetings and task work sessions on an hourly calendar; multiple blocks per task; timezone/DST-safe editing | 13/13b/21, B73 |
| B36 | Portfolio roadmap | Cross-project milestones/dependencies, ownership/health updates and rollups connected to goals | B02/B21/B28, 15/34 |
| B37 | What-if planning | Private alternative schedules, compare scenarios and explicitly publish version-checked changes without affecting live tasks while drafting | B36, 15/27 |
| B38 | Resource-aware scheduling | Preview feasible scheduling against one canonical working-calendar/capacity model; explain unschedulable work, approve before apply | B27/B36/B37, 36 |

Give **Map view** its own phase after a location field (B14). Give **Gantt
baselines/slack**, **multiple-list task membership** and **hour-scale task date
semantics** separate phases as well. Their existing foundations are 15, B03/B20,
and 13/15 respectively. A task appearing in multiple locations must remain one
task in timers, sprint counts, notifications and rollups.

### Planning, reports and time

| ID | Deliverable | Minimum evidence for completion | Earlier work |
|---|---|---|---|
| B39 | Historical flow analytics | Time in status, lead/cycle-time distributions, CFD/control charts reconstruct reopen/move/status changes from history | B19, 26/27 |
| B40 | Sprint analytics | Burnup and sprint scope/commitment reports reconcile additions/removals with the existing burndown/velocity data | 22/27/B19 |
| B41 | Epic/release forecasting | Epic progress and release/version burndown use explicit estimation/scope rules; estimates show uncertainty, not guaranteed dates | B02/B21/B39/B40 |
| B42 | Timesheet approvals | Submit → approve/reject → lock; authorized correction creates a new review/audit trail; running timers handled explicitly | 21/27/B05 |
| B43 | Richer time entries | Taskless work, entry tags, original/remaining estimate semantics and permission-safe billable reports; split independent pieces into phases | 21/B27 |
| B44 | Scheduled reports/subscriptions | Per-recipient permission-filtered saved-filter/dashboard delivery, timezone schedule, export snapshot and retries | 14/19/26/38 |
| B45 | Dashboard card library expansion | Add historical, portfolio, content and time cards incrementally; every card has correct units, sharing and matching drill-down | B36/B39–B44, 26 |

**Parallel/team sprints** require a separate phase: replace project-wide active
sprint uniqueness only after defining team/board ownership (B04/B28). **Sprint
series and rollover automation** are another feature on 22/24/28, including a
catch-up policy. Keep both distinct from adding charts in B40.

**TFQL expansion** is also separate from B28: history operators (`WAS`/`CHANGED`
equivalents), parent/link/release/team predicates and query-function limits need
an explicit grammar/AST compatibility plan. Project notification-recipient
schemes are a distinct extension of 19/B04/B05, not a substitute for individual
preferences or report subscriptions.

### Knowledge, communication and media

| ID | Deliverable | Minimum evidence for completion | Earlier work |
|---|---|---|---|
| B46 | Shared rich-text editor | Use consistent WYSIWYG blocks/formatting/mentions across tasks, docs and comments; preserve unknown blocks and old content on migration | 06/17/23/44 |
| B47 | Concurrent text editing | Two clients edit the same document/description without lost text; defined convergence, reconnect, revisions and permission revocation | B46, 16/23/30 |
| B48 | Inline document discussion | Anchored comments, resolve/reopen and suggestions survive normal edits and respect page/item access | B46/B47, 17/23 |
| B49 | Trusted wiki lifecycle | Designated owners, verified/review-due content, edit protection and discoverable canonical pages | 23/B05, 19 |
| B50 | Synced content blocks | One block reused across pages, safe source permission checks, version history and explicit unlink/copy behavior | B46/B47/B06 |
| B51 | Embeddable external content | Safe link preview/embed policies, provider allowlists and offline/error fallbacks; begin with a single provider | 18/23/32 |
| B52 | Embedded work views | Live list/table/board inside a document, preserving viewer permissions and underlying saved-view configuration | B28/B29, 23 |
| B53 | Document import/export | Import Markdown/HTML/DOCX with attachment/link mapping; export PDF/HTML/Markdown with reliable RTL layout; phase by format | B46, 23/29/31 |
| B54 | Reusable content templates | Extend the existing template engine to docs/pages/views/checklists/whiteboards/locations; separate each entity's semantics into its own phase | B03/B23/B29/B33, 35 |
| B55 | Conditional forms | Nested show/hide rules, validated hidden prefills, internal-only forms and accessible stepped layout, without bypassing field validation | 33/B10/B15 |
| B56 | Chat files | Reuse secure uploads in channels/DMs with membership-scoped preview/download and offline-send recovery | 18/30/43 |
| B57 | Chat/content search | Search message/thread content with room permissions, history edits/deletion and access revocation reflected promptly | 20/43/B56 |
| B58 | Actionable chat | Turn a message into a linked task/follow-up and resolve it from personal work; separate assignee/access from channel membership | 43/B25, 06/48 |
| B59 | Scheduled messages/comments | Durable scheduled delivery, author-time permission recheck, cancel/edit, dedupe and timezone handling | 17/38/43 |
| B60 | Channel posts | Rich titled announcements with searchable/threaded discussion; ship pin/forward/quote/custom-emoji variants as later small phases | 43/B46/B57 |
| B61 | Inbound email | Create tasks/comments/channel messages from scoped addresses; threading, attachment validation, sender checks and loop prevention | 17–19/32/43 |
| B62 | Clips/voice messages | Consent-aware screen/voice capture, secure upload, playback, timestamp links/comments and export across supported platforms | 18/17/43 |
| B63 | Media proofing | Image/PDF/video annotations anchored to a specific file version, assigned review and safe coordinate/time mapping | 18/B25/B69 |
| B64 | Calls and screen sharing | Permission-checked room join, voice/video/screen sharing, reconnect and explicit recording consent; provider integration first is an option | 16/43/B06 |
| B65 | Meetings hub | Upcoming/recorded meetings with related notes, participants, join links and linked action items; do not require AI to make it useful | B35/B64, 23 |
| B66 | Private notes/personal list | Private quick capture with controlled conversion to a task/doc; no unintended workspace visibility | 06/23/48/B06 |
| B67 | Personal priorities | Manually ordered priority queue independent of due dates, profile visibility policy and sync across devices | 06/16/48 |
| B68 | People/team directory | Profiles, manager/team relationships, custom people fields, expiring availability/focus status; split distinct user-visible extensions | B04, 03/16/19 |
| B69 | Attachment versions | Preserve versions/checksums and restore/compare without invalidating anchored reviews; add office previews/image edits separately | 18/27 |

### Automation, integrations and capture

Each connector below needs its **own phase per provider and user-visible job**.
An API platform or connector framework does not count as all its adapters.

| ID | Deliverable | Minimum evidence for completion | Earlier work |
|---|---|---|---|
| B70 | Public API completion | Documented CRUD/list/export coverage for enabled domains, pagination, scopes, idempotency and deprecations; add OAuth app registration/consent as a separate phase | 32 and each domain |
| B71 | Source-control connection | Start with GitHub: link branches/commits/PRs by task key, signed replay-safe webhooks, installation revocation; GitLab/Bitbucket are separate adapters | 32/B21 |
| B72 | Delivery context | Build/deploy/environment data alongside tasks/releases; vulnerability ingestion is a separate feature/provider | B71/B21, 32 |
| B73 | External calendars | Google Calendar first, then Outlook; authenticated event/task mapping, cancellation, recurrence and conflicts; iCal feeds are a separate one-way feature | 13/28/32 |
| B74 | Faithful Jira migration | API-based resumable import preserving types, epics, components, versions, history, links, fields, people, time and attachment binaries with a loss report | 29/B01/B02/B09/B21 |
| B75 | Faithful ClickUp migration | Preserve hierarchy, multi-list identity, actual checklist/custom-field data, docs/time/files and supported permissions; report unsupported source data explicitly | 29/41/B03/B09/B23 |
| B76 | Two-way business-system sync | Begin with Jira; per-field direction/source IDs, deletes, replay, conflict handling and loop prevention; each CRM/helpdesk provider is another phase | B70/B74 |
| B77 | Connected search | Begin with one external source, e.g. Drive; enforce source ACLs at query/delivery, handle revoked tokens, delete stale indexed content | 20/B06, provider connection |
| B78 | Browser/email capture extension | Capture URL/selection/email/screenshot to a chosen project with minimum browser permissions; reusable server validation | 06/18/21/32 |
| B79 | Native mobile capture | OS share targets and task/reminder widgets, cold/deep links, offline drafts and runtime permission checks; Siri/watch support separate | 25/30/38, B24 |
| B80 | Desktop global capture | Global shortcut, quick create, tray timer and update behavior on each desktop OS; clipboard/launcher functionality requires a separate product decision | 21/25/38 |

Promote these automation capabilities as **separate phases**, all extending 24:
scheduled rules; workspace/multi-project scope; branches/iteration over bounded
related sets; inbound webhook triggers; reusable rule versions/templates; and
provider-backed email/chat/SCM actions. Preserve dry run, actor permission ceilings,
loop guards and run explanations. Require durable execution/retry verification
before scheduled or external side effects. A successful preview is not a
successful send.

Add an **App Center/connector registry** separately from OAuth: admins need to
see installed apps, personal versus workspace connections, permitted scopes,
token health and revoke/uninstall effects. Slack and Teams task creation,
notifications and previews are separate native adapters. Drive/OneDrive/Dropbox/
Box/SharePoint attachments are separate from searching their content. A safe
**MCP server** on existing scoped APIs is another independent phase; it must not
silently bypass interactive authorization or DPoP/API-token policy.

### Enterprise, advanced content and AI

| ID | Deliverable | Minimum evidence for completion | Earlier work |
|---|---|---|---|
| B81 | SCIM provisioning | Idempotent create/update/group membership/deactivate, scoped tokens and immediate session/grant revocation | 37/B04/B05, 40 |
| B82 | SAML SSO | Revisit the recorded OIDC-only decision; metadata/certificate rotation, audience/replay validation and recovery path tested | 37 |
| B83 | Organization session/security policies | Idle/max-session limits, login alerts, trusted-domain/network policy and safe exceptions; do not treat session labels as policy | 01/37/39/40 |
| B84 | Content retention and privacy controls | Policy-driven deletion/export, legal retention exceptions, chat/files/index/cache/backup implications and audit; split policy areas before building | 18/27/29/30/38/43 |
| B85 | Organization branding | Workspace logo/color/domain/email/public-page branding with accessible contrast and per-workspace boundaries | 02/33/38/44/B08 |
| B86 | Native Sheets | Permission-aware spreadsheet documents, formulas, shared editing and linked task data; a task table is not a general spreadsheet | B11/B46/B47 |
| B87 | Permission-aware AI Q&A/search | Cited answers from accessible tasks/docs/chat, withheld private sources, abstention when unsupported and no forced cloud dependency | 20/23/43/B06/B10 |
| B88 | AI writing/summaries | Draft/translate/summarize in existing editors with source context, preview and explicit acceptance before replacing user text | B46/B87 |
| B89 | AI fields/triage | Summary/category/sentiment/translation and suggested assignee/priority/type, schema validation and stale/regenerate state | B01/B09/B87 |
| B90 | Configurable agents | Permission-limited tools, schedules/triggers, reusable instructions, bounded runs and auditable review of proposed side effects | B70/B87 and durable jobs |
| B91 | AI meeting notes | Optional authorized recording/transcription, speaker/consent policy, linked notes/action items, retention and provider failure states | B62/B64/B65/B84 |
| B92 | Dictation/voice assistant | Transcription with editable preview and user dictionary; distinguish native OS capture from sending audio to a provider | B79/B80/B88 |
| B93 | Generated artifacts | Generate reports/slides/apps as reviewable artifacts; isolated execution, versioning/sharing/export; never execute generated code with server credentials | B70/B87/B90 |
| B94 | AI governance | Admin enable/disable, local or BYOK providers, per-user/tool budgets, usage audit, data routing and redaction; implement **before** enabling any AI feature | B05/B10, 27/38 |
| B95 | Research and external AI tools | Source-cited workspace/web research and authorized tool connections; separate browser/coding agents, skills/memory and media generation into scoped phases | B87/B90/B94 |

Although numbered later in the review, **B94 is a prerequisite of B87–B93 and
B95**, not the last feature to implement. Agent output and imported/retrieved
content are untrusted input; model prompts cannot grant permissions. TaskForge's
code should remain free; optional external model, telephony, maps or storage
providers can still incur operator costs. State those costs and local alternatives.

**Configuration sandbox/promotion** is an additional enterprise phase after
B09/B16: copy schemas/workflows into a sandbox, inspect diffs and publish a
version-checked migration. It is different from private schedule scenarios B37.
Passkeys/WebAuthn are a worthwhile security addition, but not asserted here as
a catalog-proven parity gap. Reuse the starter's supported auth path if enabled.

## Related Jira product expansion tracks

These are included for the broad interpretation of “all Jira features,” but
they must not inflate claims about what plain Jira Software already provides.
Use J21–J23 to derive full phase documents if these tracks are promoted.

| Track | Separate feature candidates | Reuse / minimum acceptance |
|---|---|---|
| Service requests | Customer portal; request types/catalog; agent queues; customer organizations; satisfaction surveys | Extend 33/19/B07/B61; customers see only entitled requests, agents retain internal notes |
| Service commitments | SLA clocks; escalation/routing policies | Reuse working calendars/notifications; define pause/resume, priority change, DST, reopens and breach history |
| Incident response | Alert intake/dedup; on-call schedules; incident command/timeline; post-incident reviews | Provider routing and acknowledgements verified end to end; link incidents, owners and follow-up tasks |
| Problem management | Problem records, related incidents, known errors/workarounds and investigation lifecycle | Reuse typed work items, links and wiki; report recurrence and remediation progress |
| Change enablement | Risk-based change requests; approval/CAB workflow; change calendar and deployment gates | Reuse B18/B21/B72; reject/approve cannot race a deployment gate |
| Assets/configuration | Asset inventory/lifecycle; typed configuration items; service/dependency catalog; discovery/import adapters | Separate graph from task hierarchy, enforce object access and preserve lifecycle/audit; adapters per source |
| Service knowledge | Searchable customer-facing articles and request deflection | Reuse B08/B49; publish only intended content and trace article/request relationships |
| Product discovery | Idea intake; customer insights/evidence; scoring formulas; prioritization matrix; published discovery roadmap; delivery linkage | Reuse B11/B21/B36/B08; preserve evidence, show why an idea ranks, track linked delivery without copying tasks |

Do not create a single “JSM phase” or “Product Discovery phase” containing all
these features. Likewise, native test-case management, project budgets/costs,
planning poker, risk registers and retrospective boards are useful optional
improvements, but should not be labeled native Jira parity solely because a
Marketplace extension offers them.

## Long-tail register needed before claiming complete parity

The family tables deliberately do not certify every catalog entry. The next
inventory pass must record **one row per supported competitor behavior** with:
source/anchor and date, GA/beta/deprecated status, source plan, TaskForge
equivalent, implementation path, precise differences, acceptance test, platform
matrix, owner and last verified result. Deduplicate equivalent behaviors while
preserving aliases. Keep `unassessed`, `excluded` and `planned` separate from
`verified`.

Explicitly retain these remaining surfaces; they are not implicitly covered by
a generic “integrations,” “AI” or “polish” row:

- **Provider inventory:** ClickUp's 115 integration entries and eight two-way
  sync entries, plus Jira development/security integrations. Distinguish native,
  partner-built, embedded, MCP-only, deprecated and one-way connections. Track
  GitHub/GitLab/Bitbucket; Slack/Teams/Discord/Google Chat; Google/Outlook/iCal;
  Drive/Box/Dropbox/OneDrive/SharePoint; Figma/design embeds; Sentry/Datadog;
  Salesforce/HubSpot/Pipedrive; Zendesk/Intercom/Freshdesk/ServiceNow;
  Make/Zapier/Unito and the remaining named providers individually. A framework
  is not their implementation.
- **Migration adapters:** Trello, Asana, monday.com, Notion, Confluence,
  Basecamp, Todoist, Wrike, Slack history and spreadsheet formats. Native
  Jira/ClickUp import completeness still takes priority over breadth.
- **Views/data:** Map, Gantt baseline/slack, hour-scale scheduling,
  project/location overviews, print/PDF/image/spreadsheet variants, subtasks in
  multiple lists, task conversion/duplication/archiving, covers, task-description
  history, filtered creation defaults and consistent bulk behavior. Assess what
  the existing templates/history already supply before declaring it missing.
- **Editing/knowledge:** math, columns, tables, advanced block selection,
  rich previews, public docs, tags/covers and protected pages. Unknown-block
  preservation alone does not mean the Flutter editor can edit that block.
- **Small daily behaviors:** personal list versus private notes, independent
  priorities, delegated reminders, save-for-later, taskless time, time tags,
  focus status/urgent-message handling, chat forwards/quotes/pins/custom emojis
  and scheduled email. Each needs a disposition even when small.
- **Platforms:** Android/iOS widgets, share targets, Siri/watch support,
  desktop system-wide shortcuts/tray/clipboard/launcher, offline web/doc editing
  and per-platform capture limitations. Cross-platform compilation is not
  verified feature equality.
- **Administration:** ownership transfer, guest-invite restrictions, public
  sharing inventory, people export/custom fields, consistent recycle-bin and
  retention behavior, sandbox promotion, user color themes, natural-language
  dates and feedback/reporting. SMS 2FA needs an explicit decision against the
  existing authenticator-first security policy, rather than silent omission.
- **AI breadth:** personal assistant history/memory, reusable prompts/skills,
  agent templates/analytics, model controls, meeting auto-join/dedup, transcript
  languages, voice dictionary, desktop/browser entry points, live/co-edited
  artifacts, browser and coding agents, generated images/video and associated
  capture/sandbox/privacy constraints. Beta/Labs experiences remain separately
  labeled. Brand-specific credit sales are excluded, usage controls are not.
- **Goal/schedule consistency:** currency targets and contributor sharing;
  recompute at-risk goals when time passes, not only on a progress event; one
  canonical calendar model for timeline, workload, sprints and approvals;
  explicit parent/child date and effort rollups.

## Recommended next phase sequence

After reconciling the existing release gates, these are the first ten phase
**candidates**, numbered only as a proposal. No phase 50–59 files exist yet.
Architecture and complete acceptance/test sections must be written before
implementation. The order favors shared foundations over visually impressive
features that would have to be rebuilt on top of the wrong data model.

ICE is a planning aid: **impact × confidence ÷ effort**, each scored 1–5.
Effort is relative engineering complexity, not days. Scores are editor judgment
based on the evidence above, not customer research. Dependencies override score
order; the table is deliberately not sorted mechanically by ICE.

| Proposed phase | Single feature | Audit ID | Impact / confidence / effort | ICE | Dependency |
|---|---|---|---|---:|---|
| 50 | Custom work-item types | B01 | 5 / 5 / 3 | 8.3 | Existing 06/10/14/29 |
| 51 | Typed epic/initiative hierarchy | B02 | 5 / 5 / 4 | 6.3 | 50, existing 08/09 |
| 52 | Teams/user groups | B04 | 4 / 5 / 2 | 10.0 | Existing 03/04/17 |
| 53 | Project-specific roles/permission schemes | B05 | 5 / 5 / 4 | 6.3 | 52, existing 04/05 |
| 54 | Item-level access policies | B06 | 5 / 5 / 4 | 6.3 | 53, existing 16/20/27/30 |
| 55 | Guests/limited collaborators | B07 | 5 / 5 / 3 | 8.3 | 53/54 |
| 56 | Workspace location hierarchy | B03 | 5 / 4 / 5 | 4.0 | Existing 02/05/45; review 51/54 interactions |
| 57 | Shared custom-field catalog | B09 | 4 / 5 / 3 | 6.7 | 56, existing 10 |
| 58 | Field-level read/edit permissions | B10 | 5 / 5 / 3 | 8.3 | 53/57 |
| 59 | Formula fields | B11 | 4 / 5 / 3 | 6.7 | 57/58 |

This candidate order includes the permission and field prerequisites needed for
formulas. Product-release work (B21) follows its own resolution-semantics phase
(B19) in the software-delivery wave; deploying TaskForge is not that feature.

For 56, first record a model decision for the relationship between existing
`Project` and new Space/Folder/List concepts. Preserve task identifiers, existing
URLs, tenant scoping, import identities and offline cache migrations. Avoid
confusing chat's existing `ChatSpace` with an organizational space.

Follow with focused daily-work gaps (checklists, assigned comments, move/merge,
workspace views), software planning/reporting, useful native connectors,
collaborative knowledge/media, enterprise features, and optional AI. Bring AI
governance forward before any AI launch. Related service/discovery tracks can
then reuse those foundations without forking the task engine.

## Definition of parity for each new feature

A competitor feature earns `verified equivalent` only when its acceptance checks
cover data behavior, permission boundaries, error/concurrency handling,
import/export/API support, sync/offline behavior where applicable, keyboard and
RTL use, and the declared supported platforms. Document deliberate differences
and external service requirements. Require real integration evidence for a
connector, real simultaneous clients for co-editing and real device measurements
for platform/performance claims.

Retain TaskForge's differentiators while adding breadth: self-hosting without
seat paywalls, keyboard flow, Persian/Arabic/Pashto and Jalali support, bounded
queries/virtualized views and reliable offline work. Enable optional features per
workspace/project so a new team does not inherit every advanced screen.

## Official sources

Fetched/reviewed on 2026-12-02. These are vendor documentation snapshots; plans,
feature names and beta status can change. Recheck the exact behavior before
writing a new phase specification. Sources establish competitor capabilities,
not that TaskForge's proposed implementation is already designed or validated.

- **C1:** [ClickUp — all features](https://clickup.com/features). Basis for the
  52-category coverage register, its counts and the ClickUp-specific gap names.
- **J1:** [Jira — features](https://www.atlassian.com/software/jira/features).
- **J2:** [Jira work types](https://support.atlassian.com/jira-cloud-administration/docs/what-are-issue-types).
- **J3:** [Configure work-type hierarchy](https://support.atlassian.com/jira-cloud-administration/docs/configure-the-issue-type-hierarchy/).
- **J4:** [How Jira permissions work](https://support.atlassian.com/jira-software-cloud/docs/how-do-jira-permissions-work) and [project roles](https://support.atlassian.com/jira-cloud-administration/docs/manage-project-roles).
- **J5:** [Update work-item security levels](https://support.atlassian.com/jira/kb/how-to-update-issue-security-levels-on-new-and-existing-issues).
- **J6:** [Configure a project/space: types, workflows, screens and fields](https://support.atlassian.com/jira-cloud-administration/docs/configure-a-project/).
- **J7:** [Workflow editor and rule types](https://support.atlassian.com/jira-cloud-administration/docs/what-is-the-new-workflow-editor).
- **J8:** [Configure time tracking](https://support.atlassian.com/jira-cloud-administration/docs/configure-time-tracking).
- **J9:** [Jira components](https://support.atlassian.com/jira-software-cloud/docs/what-are-jira-components).
- **J10:** [Releases and versions](https://support.atlassian.com/jira-software-cloud/docs/enable-releases-and-versions).
- **J11:** [Parallel sprints](https://support.atlassian.com/jira-software-cloud/docs/use-parallel-sprints).
- **J12:** [Saved filters, permissions and subscriptions](https://support.atlassian.com/jira-software-cloud/docs/manage-filters).
- **J13:** [Generate a report](https://support.atlassian.com/jira-software-cloud/docs/generate-a-report) and [report catalog](https://support.atlassian.com/jira-software-cloud/docs/track-and-analyze-your-teams-work-with-reports).
- **J14:** [Plan settings, sources, program boards and scheduling](https://support.atlassian.com/jira-software-cloud/docs/change-your-advanced-roadmaps-plan-settings).
- **J15:** [Planning scenarios](https://support.atlassian.com/jira-software-cloud/docs/what-are-scenarios-in-advanced-roadmaps).
- **J16:** [Teams and releases in plans](https://support.atlassian.com/jira-software-cloud/docs/add-teams-and-releases-to-your-advanced-roadmaps-plan).
- **J17:** [Development information on work items](https://support.atlassian.com/jira-software-cloud/docs/view-development-information-for-an-issue/).
- **J18:** [Security-tool integration](https://support.atlassian.com/jira-cloud-administration/docs/integrate-with-a-security-tool).
- **J19:** [Notification schemes](https://support.atlassian.com/jira-cloud-administration/docs/configure-notification-schemes).
- **J20:** [Jira Cloud plan capabilities](https://support.atlassian.com/jira-cloud-administration/docs/explore-jira-cloud-plans).
- **J21:** [Jira Service Management feature families](https://www.atlassian.com/software/jira/service-management/features).
- **J22:** [Jira Service Management ITSM details](https://www.atlassian.com/software/jira/service-management/features/itsm).
- **J23:** [Jira Product Discovery features](https://www.atlassian.com/software/jira/product-discovery/features).
