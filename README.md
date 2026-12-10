# Cookie Cats — Player Retention & Gameplay Engagement

**Product analytics | A/B testing | MySQL | DBeaver | Tableau Public**

## Project overview

This independent portfolio project investigates player retention and gameplay engagement using behavioural data from 90,189 mobile game players. It compares two experimental configurations of Cookie Cats, in which a progression gate is placed at level 30 or level 40.

The objective is to explore whether gate placement is associated with player retention, how engagement differs across retention groups, and whether those engagement patterns differ between gate versions. The current analysis is descriptive; statistical inference is planned as a subsequent stage.

## Dataset

The original dataset contains 90,189 player records and five variables.

| Variable | Description |
| --- | --- |
| `userid` | Player identifier |
| `version` | Experimental configuration (`gate_30` or `gate_40`) |
| `sum_gamerounds` | Total number of game rounds played |
| `retention_1` | Whether the player returned on Day 1 |
| `retention_7` | Whether the player returned on Day 7 |

The original groups contain 44,700 players (Gate 30) and 45,489 players (Gate 40).

**Analysis populations:** The SQL retention-rate comparison excludes 3,994 players with zero recorded rounds, leaving 86,195 observations. The retention-group and engagement analyses use all 90,189 players. These populations must not be confused: the filtered retention rates are not full-assignment retention rates, and excluding players based on post-assignment behaviour may introduce selection bias.

## Analytical workflow

1. **Data validation:** inspect data types, missing and empty values, duplicate player IDs, categorical values and negative or zero round counts.
2. **Feature engineering:** preserve the original table and derive four mutually exclusive retention groups using `CASE WHEN`.
3. **Descriptive statistics:** calculate counts, minima, maxima, means, medians, first and third quartiles, and interquartile ranges.
4. **SQL refactoring:** replace repeated group-specific calculations with window functions (`ROW_NUMBER()`, `COUNT() OVER`, `PARTITION BY`), multi-column grouping and nested queries. Quartiles in the final partitioned analysis use the median-of-halves method, excluding the central observation for odd group sizes.
5. **Tableau visualisation:** export summary tables to CSV and build a dashboard with retention comparisons, KPI cards, player segmentation, median and quartile interval charts, findings and limitations.

## Key findings

### Retention by gate placement

Among players with at least one recorded round:

| Retention checkpoint | Gate 30 | Gate 40 | Absolute difference (30 − 40) |
| --- | ---: | ---: | ---: |
| Day 1 | 46.75% | 46.22% | +0.53 pp |
| Day 7 | 19.84% | 19.03% | +0.81 pp |

Gate 30 shows slightly higher observed retention at both checkpoints. Based on the rounded rates, its relative advantage over Gate 40 is approximately 1.15% on Day 1 and 4.26% on Day 7.

### Retention groups and gameplay engagement

| Retention group | Players | Share | Median rounds | Q1–Q3 |
| --- | ---: | ---: | ---: | ---: |
| Both days | 13,182 | 14.62% | 130 | 67–240 |
| Day 1 only | 26,971 | 29.90% | 32 | 16–61 |
| Day 7 only | 3,599 | 3.99% | 45 | 19–95 |
| Neither day | 46,437 | 51.49% | 6 | 2–14 |

More than half of the players returned on neither measured day. The median number of rounds among players returning on both days was approximately 21.7 times that of players returning on neither day.

### Engagement by gate version within retention groups

| Retention group | Gate 30 median (Q1–Q3) | Gate 40 median (Q1–Q3) |
| --- | ---: | ---: |
| Both days | 127 (64–237) | 133 (69–243) |
| Day 1 only | 33 (16–60) | 32 (16–63) |
| Day 7 only | 43 (19–90) | 47 (19–98) |
| Neither day | 6 (2–14) | 6 (2–14) |

Observed median engagement and quartile intervals are similar between versions within each retention group. Differences across retention groups are much larger. These conditional comparisons are descriptive and do not establish causal effects or statistical equivalence.

## Dashboard

The [Tableau workbook](presentation.twb) presents four complementary visualisations: retention by gate, player counts by retention group, median engagement with quartile intervals, and engagement by gate within each retention group. It also includes key findings and data limitations for a non-technical audience.

## Repository contents

| File | Purpose |
| --- | --- |
| [cookie_cats_SQL.sql](cookie_cats_SQL.sql) | Annotated SQL learning and analysis script |
| [raw_data.csv](raw_data.csv) | Original player-level dataset |
| [raw_data_sample.csv](raw_data_sample.csv) | Smaller sample of the source data |
| [description_table.csv](description_table.csv) | Dataset dimensions |
| [player_retention.csv](player_retention.csv) | Filtered retention rates by gate |
| [rounds_statistics.csv](rounds_statistics.csv) | Descriptive statistics for four retention groups |
| [rounds_statistics_by_version.csv](rounds_statistics_by_version.csv) | Descriptive statistics for eight gate/retention combinations |
| [presentation.twb](presentation.twb) | Tableau dashboard workbook |

## Reproducing the analysis

- Use MySQL 8+ (window functions required) and import `raw_data.csv` into the defined `raw_data` table after creating the schema. The script does not include an automated CSV import step.
- Run the analysis sections in order and export the resulting summary tables to CSV. The script includes learning exercises and a `TRUNCATE` statement after the retention calculation; skip that statement if retaining its results. **Do not run the initial `DROP DATABASE first_database` against an existing database containing data you want to keep.**
- Open `presentation.twb` in a compatible Tableau version and reconnect the CSV sources to their downloaded locations. The workbook references local file and extract paths, so extracts may need to be recreated. The exported CSVs are included for inspecting the results without running SQL.

## Limitations and future work

- It is unknown whether players reached their assigned gate.
- Level completion times, progression histories and qualitative player feedback are unavailable.
- Absence on Day 1 or Day 7 does not establish permanent abandonment.
- The filtered retention comparison excludes zero-round players; an analysis of all originally assigned players is needed for the primary experimental comparison.
- Retention categories are post-assignment outcomes, so within-category engagement comparisons should not be interpreted as causal estimates.

Future work will use R to explore statistical distributions, confidence intervals, hypothesis testing and effect sizes, including the practical significance of retention differences. This will complement the completed descriptive analysis and Tableau dashboard.

**Status:** Descriptive SQL analysis and Tableau dashboard completed; statistical inference planned.

**Data provenance:** The original dataset source and licence are not documented in the existing project files.
