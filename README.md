# D1 Women's Basketball Performance Analysis

**BAIS 6050 | Fall 2026**  
**Team:** Hana Bui, Logan Kee, and Rynnie Sachdev

## 1. Project Purpose and Audience

Our Oracle APEX project helps NCAA Division I women's basketball coaches explore performance statistics associated with winning. The analysis covers seasons 2022 through 2026 and compares game results, season-to-season patterns, defense, game location, and rebounding. Coaches can use the reports to identify strengths and areas for improvement. The application explores past performance; it does not predict results.

## 2. Public Oracle APEX Application

Our team built one Oracle APEX application with five analytical questions, reports for the underlying database tables, and charts for selected analyses. A team dropdown lets users compare game-location results. The team fixed the public runtime link after the presentation and tested access without signing in. All required pages should be retested before submission.

**[Open the public Oracle APEX application](https://oracleapex.com/ords/r/tippie_msba/d1-women-s-basketball-performance-analysis/home)**

## 3. Data Sources, Scope, and Database Design

The main source is the course Love Data Week women's basketball dataset, including `team_box.csv` and `games.csv`. The project scope is NCAA Division I women's basketball for the 2022–2026 seasons. Five related tables organize the data: `TEAMS`, `CONFERENCE`, `GAME`, `TEAM_SEASON`, and `PERFORMANCE`. `TEAM_SEASON` records conference membership by season, so conference changes are represented correctly. `PERFORMANCE` stores each team's game-level statistics. The final keys and data types should be verified against Oracle.

## 6. Data Selection, Cleaning, and Loading

We selected NCAA Division I women's basketball data from 2022 to 2026 using the Love Data Week dataset. We prepared the data by checking for duplicates, missing values, and inconsistent records such as `team_location`, `team_abbreviation`, and `team_display_name`. Additionally, the original basketball dataset was filtered to include only games played between Division I women's basketball teams. A list of Division I programs was created to identify eligible teams and remove games involving non-Division I opponents. We used the `team_box` dataset for most tables and the `games` dataset for the `GAME` table. We also organized conference information by season to account for teams changing conferences.

The data was organized into five relational tables: `TEAMS`, `CONFERENCE`, `GAME`, `TEAM_SEASON`, and `PERFORMANCE`. Separating the data into these tables allowed us to reduce redundancy and establish relationships between teams, conferences, seasons, games, and individual team performances. The cleaned data was loaded into Oracle APEX in the following order:

| Oracle table | Cleaned file / worksheet | Load order |
| --- | --- | ---: |
| `TEAMS` | `TEAMS` | 1 |
| `GAME` | `GAME` | 2 |
| `PERFORMANCE` | `PERFORMANCE` | 3 |
| `CONFERENCE` | `CONFERENCES` | 4 |
| `TEAM_SEASON` | `Team_Season` | 5 |

## 7. Final Table Row Counts

The README.pdf reports the following final table counts:

| Final table | Final rows |
| --- | ---: |
| `TEAMS` | 363 |
| `CONFERENCE` | 33 |
| `GAME` | 26,375 |
| `TEAM_SEASON` | 1,801 |
| `PERFORMANCE` | 52,750 |

## 8. Known Limitations

Our analysis shows relationships between basketball statistics and winning, not cause and effect. Opponent strength, game schedules, game pace, and different sample sizes may influence the results. Conference rebounding averages combine data from 2022 to 2026, so seasons with more games have greater influence. Changes in conference membership and different defensive cutoffs may also affect comparisons.
