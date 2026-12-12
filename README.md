# Total Runs Lab

**MLB data engineering project by [Kevin Gray](https://github.com/kevingraycodes)**

I built Total Runs Lab to study how many runs two teams will score in a baseball game. The hard part is reconstructing what I could have known before the first pitch. A starting pitcher can change, a forecast can shift, and the same two teams can play twice in one day.

I use Python to collect and process game data, MySQL to preserve its history, and JavaScript to explore individual games in a web dashboard.

## Why a game needs its own ID

The September 25, 2026 archive contains 17 games. Here are four rows from the dashboard data, grouped by matchup.

| Away at home | Game ID | Morning market total | Runs scored |
|---|---:|---:|---:|
| BAL at NYY | 5211 | 6.5 | 12 |
| BAL at NYY | 5212 | 6.5 | 9 |
| CHC at BOS | 5209 | 6.5 | 7 |
| CHC at BOS | 5210 | 6.0 | 2 |

Baltimore and New York appear twice with the same morning total. Joining on date and teams alone could attach the 12-run result to the 9-run game. I use a separate game ID to keep each set of observations tied to the right result.

*This is a historical reconstruction using archived pregame quotes. The dashboard lets me switch between morning and final pregame views. These rows illustrate data handling, not live prediction performance.*

## How the data moves

```mermaid
flowchart TD
    A[MLB schedules and statistics] --> C[Python ingestion]
    B[Weather and market data] --> C
    C --> D[(MySQL game records and snapshots)]
    D --> E[Select records available by cutoff]
    E --> F[Reconstruct pregame estimates]
    F --> H[Compare estimates with outcomes]
    G[Final scores] --> H
    H --> I[JSON archive]
    I --> J[Interactive dashboard]
```

## Engineering decisions

- **Preserve history.** I designed a 20-table MySQL schema that separates games, teams and venues from time-stamped observations. Each game can have multiple pitcher, weather and market snapshots.
- **Prevent look-ahead bias.** My pitcher dataset checks both when a statistic was observed and when it became available. For example, an update observed at 8:55 but available at 9:05 is excluded from a 9:00 analysis.
- **Test database changes.** I applied 25 migrations to a separate test database and verified that no migrations remained pending.
- **Keep the dashboard independent of MySQL.** I export daily JSON archives so the browser can load a selected date without connecting directly to the database.

## Project status

Active development. This repository documents the architecture and selected examples. The application code, full datasets and model parameters remain private.

[Kevin Gray](https://github.com/kevingraycodes) · [PNW Optimized](https://pnwoptimized.com)
