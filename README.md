# Analytics and AI Projects

This portfolio presents four projects spanning data analytics, information retrieval, and mobile systems. It documents their methods, architecture, engineering decisions, evaluation results, and selected code excerpts. The Vancouver Land Value Index is published as an interactive Tableau dashboard. Pink Anchor and its Android client are in daily use; their production repositories remain private to protect live configuration and personal data. Chat Archive Viewer is open source, with a live demo.

Built the land value index in SQL and Tableau. Specified, designed, tested, deployed, and operated the three software systems, directing AI coding agents to write the code.

**Evidence:** [Land value index: method, results and SQL](docs/vancouver-land-value-index.md) · [Interactive dashboard](https://public.tableau.com/app/profile/yuanwei.zhao/viz/VancouverLandValueIndex2020-2026/VancouverLandValues) · [Retrieval evaluation: methodology and results](docs/retrieval-evaluation.md) · [Python hybrid search implementation](excerpts/hybrid_search.py)

## Quick Navigation

- **Land Value Index ([docs/vancouver-land-value-index.md](docs/vancouver-land-value-index.md) · [excerpts/vancouver_land_value_index.sql](excerpts/vancouver_land_value_index.sql) · [Dashboard](https://public.tableau.com/app/profile/yuanwei.zhao/viz/VancouverLandValueIndex2020-2026/VancouverLandValues))**: Matched-property index (2020 = 100) built in SQL from 1.55 million open property tax records and published as an interactive Tableau dashboard. Between the 2020 and 2026 rolls, assessed land value rose **18%** in residential zones but fell **23%** in industrial zones.
- **Offline Retrieval Evaluation ([docs/retrieval-evaluation.md](docs/retrieval-evaluation.md) · [excerpts/retrieval_eval.py](excerpts/retrieval_eval.py))**: Frozen evaluation across 73 hand-labelled real-use queries, with blind re-labelling (weighted κ = 0.79). Hybrid search improved nDCG@5 by **+14%** over keyword search (0.602 → 0.687 on the 44 queries with relevant results; paired-bootstrap 95% CI of the gain 0.02 to 0.15); a 2-fold cross-validated confidence gate cut embedding calls by **23%** and mean latency by **148 ms** (655 → 507 ms) with no detectable change in nDCG@5.
- **System Design & Code Excerpts ([docs/memory-system.md](docs/memory-system.md) · [excerpts/hybrid_search.py](excerpts/hybrid_search.py))**: SQLite FTS5 + vector retrieval scoring, write-pipeline filters, WorkManager health-sync worker, and automated monthly restore drills.
- **Full Open-Source Project ([chat-archive-viewer](https://github.com/QithYang/chat-archive-viewer) · [Live Demo](https://qithyang.github.io/chat-archive-viewer/))**: Local-only browser analytics dashboard (IndexedDB, zero server uploads) with pure-function metrics and 12 automated `node --test` unit tests.

| Project | Period | What it is |
|---|---|---|
| [Vancouver Land Value Index](#vancouver-land-value-index) | Dec 2026 | Matched-property land value index from open property tax records |
| [Pink Anchor](#pink-anchor) | Feb 2026 – present | Self-hosted memory and data service for AI assistants |
| [Pink Anchor for Android](#pink-anchor-for-android) | Mar 2026 – present | Mobile client for Pink Anchor, with a health data pipeline |
| [Chat Archive Viewer](#chat-archive-viewer) | May 2026 – present | Analytics dashboard and reader for exported AI chats |

---

## Vancouver Land Value Index

**Matched-property land value index from open property tax records** · Dec 2026

Stack: SQL (DuckDB), Tableau Public · [Interactive dashboard](https://public.tableau.com/app/profile/yuanwei.zhao/viz/VancouverLandValueIndex2020-2026/VancouverLandValues)

- Built a matched-property land value index (2020 = 100) in SQL from 1.55 million open property tax records and published it as an interactive Tableau dashboard by zoning.
- Matched every property to its own 2020 record by folio and kept its 2020 zoning, so the mix of properties stays fixed and the new residential zoning classes in the 2023 roll do not break the series.
- Found that assessed land value rose 18% in residential zones but fell 23% in industrial zones between the 2020 and 2026 rolls.

<p align="center"><a href="https://public.tableau.com/app/profile/yuanwei.zhao/viz/VancouverLandValueIndex2020-2026/VancouverLandValues"><img src="assets/land-value-dashboard.png" width="720" alt="Dashboard: assessed land value index by zoning, 2020 to 2026, and the change since 2020 for each zone"></a></p>

*The published dashboard. Selecting a bar shows one zone's trend.*

Method, results by year and how to reproduce them: **[docs/vancouver-land-value-index.md](docs/vancouver-land-value-index.md)**.

### Code excerpt

| File | Shows |
|---|---|
| [vancouver_land_value_index.sql](excerpts/vancouver_land_value_index.sql) | Base-year table, folio join, fixed-base index, export for Tableau |

---

## Pink Anchor

**Self-hosted memory and data service for AI assistants** · Feb 2026 – present

Stack: Ubuntu, Python/FastAPI, SQLite FTS5, Docker Compose, Model Context Protocol (MCP), Cloudflare Tunnel

AI assistants forget everything between conversations and between apps. Pink Anchor is one private store for my notes, project documents, conversation summaries and health data. Assistants read and write it through MCP tools.

- Designed 7 multi-action MCP tools through which AI assistants read and write memory, grouping actions to save context-window space, and combining Chinese full-text and vector search for retrieval.
- Deployed 8 Docker Compose services, rebuildable with one command, on a 2 GB RAM virtual server secured by Cloudflare Tunnel as the only web entry, a default-deny firewall and key-only SSH.
- Automated daily off-site backups of 177,000+ records, from notes, project documents and conversation summaries to health data, and monthly restore drills that check integrity and row counts. Added failure alerts and pre-commit secret scanning.

![Pink Anchor architecture](assets/architecture.svg)

### How the memory works

The full write-up is in **[docs/memory-system.md](docs/memory-system.md)**. In short:

- **Seven tools instead of thirty-six.** Every tool description is sent to the assistant at the start of each conversation and uses up context. Each tool takes an `action` argument (`search`, `create`, `update`, `delete`, `audit`, ...), so the whole set costs about 2,500 tokens.
- **One write path for every client.** New memories are rate-limited, checked against recent entries for duplicates, and merged into an existing entry when they cover the same subject.
- **Two search paths.** Chinese full-text search (SQLite FTS5 with word segmentation) runs alongside vector search. Scores combine keyword relevance, recency and a bonus when both paths agree. When the top rule-based score is already high, the vector call is skipped; if the vector service is down, search falls back to full-text only.
- **A rule that came from a bug.** A query made only of function words ("do you remember?") gives full-text search nothing to match. Search must continue to the vector path instead of returning empty.

### Retrieval evaluation

Benchmarked on 73 real logged queries, all relevance labels assigned by hand (intra-rater blind re-label agreement: weighted κ = 0.79). On the 44 queries with relevant memories, nDCG@5 rose 14% over BM25; a confidence gate that skips the vector call when the top rule-based score is high cut embedding calls and mean latency by 23%, with no measurable quality loss under cross-validation. Method and results: **[docs/retrieval-evaluation.md](docs/retrieval-evaluation.md)**.

### Backups and restore drills

- Every day, nine items are copied off-site. The database is copied with SQLite's online backup API so recent write-ahead-log changes are not lost. Any failed item sends an alert.
- On the 1st of each month a drill downloads the latest off-site backup, checks file sizes against the manifest, runs `PRAGMA integrity_check`, compares row counts with the live database and confirms every archive opens. Every monthly drill since August 2026 has passed all 24 checks.

### Code excerpts

| File | Shows |
|---|---|
| [hybrid_search.py](excerpts/hybrid_search.py) | Full-text + vector search, scoring, fallback |
| [memory_write_filters.py](excerpts/memory_write_filters.py) | Content filters, rate limit, duplicate check, merge |
| [mcp_tools.py](excerpts/mcp_tools.py) | Multi-action MCP tools |
| [monthly_restore_drill.sh](excerpts/monthly_restore_drill.sh) | Monthly restore drill checks (trimmed excerpt; the full drill runs 24 checks) |

---

## Pink Anchor for Android

<img src="assets/android-icon.png" width="88" alt="Pink Anchor app icon">

**Mobile client for Pink Anchor, with a health data pipeline** · Mar 2026 – present

Stack: Kotlin, Jetpack Compose, Room, WorkManager, Health Connect

- Designed the app as Pink Anchor's mobile client: a home dashboard of health data, plus memory, diary, gallery and server-monitor views, with its own paired login and background sync every 15 minutes.

- Specified the pipeline from a wearable through Health Connect and the app to FastAPI, SQLite and MCP tools, with idempotent uploads of 7 record types and nightly roll-ups of older heart-rate and step data.
- Reproduced a silent sync failure on a real device and confirmed from app and server logs that clearing app storage had revoked Health Connect permissions. Directed the fix and verified it in the release build.

![Health data pipeline](assets/health-pipeline.svg)

### Screens

<p align="center"><img src="assets/android-home.png" width="320" alt="Home screen with daily note, countdowns, steps, heart rate, sleep, cycle and screen time cards"></p>

*Screenshots from my own phone. The home screen combines captures from different days.*

<p align="center">
<img src="assets/android-menu.png" width="200" alt="Navigation menu">
<img src="assets/android-memory.png" width="200" alt="Memory list with category filters">
<img src="assets/android-monitor.png" width="200" alt="Server monitor with containers, resources and service checks">
<img src="assets/android-settings.png" width="200" alt="Settings with server connection status">
</p>

### The silent sync failure

After app storage was cleared, health data stopped reaching the server and the app showed no error. I reproduced it on my phone and matched the phone's logs against the server's request log. Clearing storage had also revoked the Health Connect permissions, so the background job failed its permission check and exited without telling anyone. The fix makes the job report the reason, shows the real sync status, and links straight to the screen where access can be granted again. I built the signed release and verified the fix on the device.

### Code excerpt

| File | Shows |
|---|---|
| [HealthSyncWorker.kt](excerpts/HealthSyncWorker.kt) | Background sync, permission check, idempotent upload, retry |

---

## Chat Archive Viewer

**Analytics dashboard and reader for exported AI chats** · May 2026 – present

Stack: JavaScript, SVG, IndexedDB, GitHub Pages · [github.com/QithYang/chat-archive-viewer](https://github.com/QithYang/chat-archive-viewer)

- Designed an analytics dashboard that turns an AI chat export into a usage profile: activity over time, daily and weekly rhythm, each side's share of the writing, topics from conversation titles, and top words in Chinese and English.
- Defined every metric in the repository README, with choices that hold up on real data: only visible messages count, all times are local, and heatmap colours follow quartiles so the scale suits light and heavy users alike.
- One pure function computes every figure, checked by 12 automated tests on edge cases such as streaks across a month boundary and mixed Chinese and English text. Everything runs in the browser; no data is uploaded.
- The reader shows conversations with Markdown and thinking blocks, with search, bookmarks and a timeline, in English or Chinese.

**[Live demo](https://qithyang.github.io/chat-archive-viewer/)** (opens on the dashboard)

<p align="center"><img src="assets/viewer-stats-overview.jpg" width="640" alt="Dashboard overview: conversations, messages, time span, active days, longest streak, late-night chats, and each side's share of characters"></p>

<p align="center">
<img src="assets/viewer-tile-activity.jpg" width="266" alt="Activity over time: daily heatmap and characters per month">
<img src="assets/viewer-tile-rhythm.jpg" width="266" alt="Weekly and daily rhythm">
<img src="assets/viewer-tile-topics.jpg" width="266" alt="Topics from conversation titles">
</p>
<p align="center">
<img src="assets/viewer-tile-words.jpg" width="266" alt="Top words for each side, in Chinese and English">
<img src="assets/viewer-tile-reader.jpg" width="266" alt="Reader with Markdown and a thinking block">
<img src="assets/viewer-tile-mobile.jpg" width="266" alt="Dashboard on a phone">
</p>

*Dashboard overview, then activity over time, weekly and daily rhythm, topics from titles, top words, the reader, and the dashboard on a phone. Screenshots use synthetic sample data; my own archive holds 11,000+ messages.*
