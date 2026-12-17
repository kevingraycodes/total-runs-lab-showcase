# Total Runs Lab

**MLB run projections and market analysis** · Developed by [Kevin Gray](https://github.com/kevingraycodes)

I'm building Total Runs Lab for people who follow Major League Baseball and want to compare projected scoring with sportsbook over/under lines. The goal is to give users one place to see how many runs both teams are expected to score, how that estimate changes before first pitch, and how well past projections held up.

## Project vision

I plan to offer Total Runs Lab as a subscription web application. On a typical game day, subscribers will be able to:

1. **Scan the day's games.** Compare projected run totals with available sportsbook lines and prices.
2. **Explore a matchup.** Review starting pitchers, recent bullpen workload, team performance, weather and ballpark conditions alongside morning and final pregame projections.
3. **Evaluate the price.** Compare the model's probability of an over or under with the probability implied by the odds and see the estimated expected value at that price.
4. **Review the track record.** Revisit past projections, compare them with final scores and check how often events occurred at the probabilities the model assigned.

## Current development status

The working application is a historical research dashboard. I use it to reconstruct pregame estimates, check data quality and evaluate the model against a market benchmark. Daily forecasts and subscriber accounts are planned.

| Milestone | Progress |
|---|---|
| MySQL database | 20 tables |
| Database migrations | 25 applied in a test environment, 0 pending |
| 2026 baseline evaluation | 2,316 games |
| Historical dashboard | Game archive and research views operational |
| Model development | Testing additional inputs and validating performance |

## Dashboard overview

The September 25, 2026 archive includes 17 games. In the morning view, all 17 games had enough data for an estimate, but none met the selection criteria.

![Historical dashboard showing the morning snapshot for 17 games on September 25, 2026](overview.png)

*I reconstructed these estimates after the games from archived pregame data. The dashboard lets me switch between morning and final pregame snapshots.*

## Technology stack

| Layer | Tools | What I built |
|---|---|---|
| Data collection | Python, REST APIs | Scripts to collect game, pitcher, weather and market observations |
| Storage | MySQL, SQL | Relational tables for game records, snapshots and results |
| Dashboard | JSON, JavaScript, HTML, CSS | A date selector, filters and expandable game details |

## Data pipeline architecture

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

[SQL Example: Pregame Cutoff Handling](examples/pregame_cutoff.sql)


## Engineering decisions

- **Preserve history.** I designed a 20-table MySQL schema that separates games, teams and venues from time-stamped observations. Each game can have multiple pitcher, weather and market snapshots.
- **Prevent look-ahead bias.** My pitcher dataset checks both when a statistic was observed and when it became available. For example, an update observed at 8:55 but available at 9:05 is excluded from a 9:00 analysis.
- **Test database changes.** I applied 25 migrations to a separate test database and verified that no migrations remained pending.
- **Keep the dashboard independent of MySQL.** I export daily JSON archives so the browser can load a selected date without connecting directly to the database.

### Why a game needs its own ID

The September 25, 2026 archive contains 17 games. Here are four rows from the dashboard data, grouped by matchup.

| Away at home | Game ID | Morning market total | Runs scored |
|---|---:|---:|---:|
| BAL at NYY | 5211 | 6.5 | 12 |
| BAL at NYY | 5212 | 6.5 | 9 |
| CHC at BOS | 5209 | 6.5 | 7 |
| CHC at BOS | 5210 | 6.0 | 2 |

Baltimore and New York appear twice with the same morning total. Joining on date and teams alone could attach the 12-run result to the 9-run game. I use a separate game ID to keep each set of observations tied to the right result.

## Game details

<details>
<summary>View the expanded Chicago at Boston game</summary>

The expanded row shows the archived quote time alongside the model estimate. Chicago and Boston played twice that day, so I can check the scheduled start and final score against the game record.

![Chicago at Boston game details with a morning estimate of 6.94 runs and seven runs scored](game-detail.png)

</details>

## Research and model evaluation

I kept the 2024 calibration fixed and compared model probabilities with market probabilities adjusted for the sportsbook margin across **2,316 games** in 2026. The model scored slightly better on both Brier score and log loss. The uncertainty intervals for the differences included zero, so the evidence remains inconclusive.

The simulated return below covers only **35 selections**. Its illustrative 95% bootstrap interval ranged from **−21.8% to +42.6%**. That range includes substantial losses as well as gains.

![Research dashboard comparing model and market probability scores across 2,316 games](research.png)

## Development roadmap

- [x] Build the relational database and historical data pipelines
- [x] Verify database migrations in a separate test environment
- [x] Establish a baseline model and historical backtesting process
- [x] Build the game archive and research dashboard
- [ ] Test how pitcher, bullpen, weather and ballpark data affect forecast accuracy
- [ ] Validate model changes across additional seasons
- [ ] Schedule daily data collection and flag missing or stale inputs
- [ ] Generate and archive projections before first pitch
- [ ] Track performance against final scores as games finish
- [ ] Add user accounts and subscription management
- [ ] Launch the public platform

## Project status

Active development. This repository documents the architecture and selected examples. The application code, full datasets and model parameters remain private.

[Kevin Gray](https://github.com/kevingraycodes) · [PNW Optimized](https://pnwoptimized.com)
