-- Q1: Win vs. Loss Performance Comparison
-- APEX Page 3: Conference Wins vs. Losses
-- APEX URL: https://oracleapex.com/ords/r/tippie_msba/d1-women-s-basketball-performance-analysis/conference-wins-vs-losses
-- Primary Developer: Logan Kee
-- Purpose: Compare winning and losing team statistics
-- across conferences and seasons from 2022 to 2026.
-- Advanced SQL: CTE, CASE, conditional aggregation, HAVING.


WITH conference_averages AS (

    -- Calculate average statistics by conference,
    -- season, and game outcome.
    SELECT g.season,
           c.conference_id,
           c.conference_name,
           UPPER(p.team_winner) AS game_result,

           COUNT(*) AS team_games,
           AVG(p.field_goal_pct) AS avg_fg_pct,
           AVG(p.three_point_field_goal_pct) AS avg_3pt_pct,
           AVG(p.free_throw_pct) AS avg_ft_pct,
           AVG(p.offensive_rebounds +
               p.defensive_rebounds) AS avg_rebounds,
           AVG(p.assists) AS avg_assists,
           AVG(p.turnovers) AS avg_turnovers

    FROM performance p

    JOIN game g
        ON p.game_id = g.game_id

    JOIN team_season ts
        ON p.team_id = ts.team_id
       AND g.season = ts.season

    JOIN conference c
        ON ts.conference_id = c.conference_id

    -- Include only conference games.
    WHERE UPPER(p.team_winner) IN ('TRUE', 'FALSE')
      AND UPPER(g.conference_competition) = 'TRUE'
      AND g.season BETWEEN 2022 AND 2026

    GROUP BY g.season,
             c.conference_id,
             c.conference_name,
             UPPER(p.team_winner)
)

-- Compare winning and losing averages.
SELECT season,
       conference_name,

       -- Sample sizes for each outcome.
       MAX(CASE WHEN game_result = 'TRUE'
           THEN team_games END) AS winning_team_games,

       MAX(CASE WHEN game_result = 'FALSE'
           THEN team_games END) AS losing_team_games,

       -- Shooting percentage gaps (percentage points).
       ROUND(
           MAX(CASE WHEN game_result = 'TRUE'
               THEN avg_fg_pct END) -
           MAX(CASE WHEN game_result = 'FALSE'
               THEN avg_fg_pct END), 2
       ) AS fg_pct_gap,

       ROUND(
           MAX(CASE WHEN game_result = 'TRUE'
               THEN avg_3pt_pct END) -
           MAX(CASE WHEN game_result = 'FALSE'
               THEN avg_3pt_pct END), 2
       ) AS three_pt_pct_gap,

       ROUND(
           MAX(CASE WHEN game_result = 'TRUE'
               THEN avg_ft_pct END) -
           MAX(CASE WHEN game_result = 'FALSE'
               THEN avg_ft_pct END), 2
       ) AS ft_pct_gap,

       -- Rebounding gap.
       ROUND(
           MAX(CASE WHEN game_result = 'TRUE'
               THEN avg_rebounds END) -
           MAX(CASE WHEN game_result = 'FALSE'
               THEN avg_rebounds END), 2
       ) AS rebound_gap,

       -- Assist gap.
       ROUND(
           MAX(CASE WHEN game_result = 'TRUE'
               THEN avg_assists END) -
           MAX(CASE WHEN game_result = 'FALSE'
               THEN avg_assists END), 2
       ) AS assist_gap,

       -- Turnover gap.
       ROUND(
           MAX(CASE WHEN game_result = 'TRUE'
               THEN avg_turnovers END) -
           MAX(CASE WHEN game_result = 'FALSE'
               THEN avg_turnovers END), 2
       ) AS turnover_gap

FROM conference_averages

GROUP BY season,
         conference_id,
         conference_name

-- Require both winning and losing records.
HAVING COUNT(DISTINCT game_result) = 2

ORDER BY conference_name,
         season;



-- Q2: Team Performance Comparison
-- APEX Page 11: Team Performance Comparison
-- APEX URL: https://oracleapex.com/ords/r/tippie_msba/d1-women-s-basketball-performance-analysis/team-performance-comparison
-- Primary Developer: Logan Kee
-- Purpose: Compare team performance statistics across
-- seasons and selected conference groups.
-- Advanced SQL: CASE, aggregate functions, multiple JOINs.

SELECT t.team_display_name AS team_name,

       SUM(CASE WHEN UPPER(p.team_winner) = 'TRUE'
           THEN 1 ELSE 0 END) AS wins,
       COUNT(*) AS games,
       ROUND(AVG(p.team_score), 2) AS avg_points,
       ROUND(AVG(p.field_goal_pct), 2) AS avg_fg_pct,
       ROUND(AVG(p.three_point_field_goal_pct), 2) AS avg_3pt_pct,
       ROUND(AVG(p.free_throw_pct), 2) AS avg_ft_pct,
       ROUND(AVG(p.offensive_rebounds + p.defensive_rebounds), 2) AS avg_rebounds,
       ROUND(AVG(p.assists), 2) AS avg_assists,
       ROUND(AVG(p.turnovers), 2) AS avg_turnovers,
       ROUND(AVG(p.steals), 2) AS avg_steals,
       ROUND(AVG(p.blocks), 2) AS avg_blocks

FROM performance p
JOIN game g
    ON p.game_id = g.game_id
JOIN teams t
    ON p.team_id = t.team_id
JOIN team_season ts
    ON p.team_id = ts.team_id
   AND g.season = ts.season
JOIN conference c
    ON ts.conference_id = c.conference_id

WHERE g.season = :P11_SEASON
  AND UPPER(g.conference_competition) = 'TRUE'
  AND UPPER(p.team_winner) IN ('TRUE', 'FALSE')
  AND (
      :P11_CONFERENCE = 'ALL'
      OR c.conference_name = :P11_CONFERENCE
      OR (
          :P11_CONFERENCE = 'P5'
          AND c.conference_name IN (
              'Atlantic Coast', 'Big Ten', 'Big 12',
              'Southeastern', 'Big East'
          )
      )
      OR (
          :P11_CONFERENCE = 'NP5'
          AND c.conference_name NOT IN (
              'Atlantic Coast', 'Big Ten', 'Big 12',
              'Southeastern', 'Big East'
          )
      )
  )

GROUP BY t.team_id,
         t.team_display_name;



-- Q3: Defensive Performance Analysis
-- APEX Page 2: Defensive Performance Analysis
-- APEX URL: https://oracleapex.com/ords/r/tippie_msba/d1-women-s-basketball-performance-analysis/defensive-performance-analysis?session=110030328506132
-- Primary Developer: Rynnie Sachdev
-- Purpose: Compare win percentages across team-seasons
-- grouped by average steals and blocks per game.
-- Advanced SQL: CTEs and CASE statements.

WITH team_season_stats AS (
    SELECT
        p.team_id,
        g.season,
        AVG(p.steals) AS avg_steals,
        AVG(p.blocks) AS avg_blocks,
        COUNT(*) AS games_played,
        SUM(
            CASE
                WHEN p.team_winner = 'TRUE' THEN 1
                ELSE 0
            END
        ) AS wins
    FROM performance p
    JOIN game g
        ON p.game_id = g.game_id
    WHERE g.season BETWEEN 2022 AND 2026
      AND p.steals IS NOT NULL
      AND p.blocks IS NOT NULL
      AND p.team_winner IN ('TRUE', 'FALSE')
    GROUP BY p.team_id, g.season
),

defensive_groups AS (
    SELECT
        team_id,
        season,
        games_played,
        wins,
        CASE
            WHEN avg_steals >= 8 THEN 'High Steals'
            ELSE 'Low Steals'
        END AS steals_group,
        CASE
            WHEN avg_blocks >= 4 THEN 'High Blocks'
            ELSE 'Low Blocks'
        END AS blocks_group
    FROM team_season_stats
)

SELECT
    steals_group,
    blocks_group,
    COUNT(*) AS team_seasons,
    COUNT(DISTINCT team_id) AS teams_represented,
    SUM(games_played) AS games_played,
    SUM(wins) AS total_wins,
    ROUND(
        SUM(wins) * 100 / NULLIF(SUM(games_played), 0),
        2
    ) AS win_percentage
FROM defensive_groups
GROUP BY steals_group, blocks_group
ORDER BY steals_group, blocks_group;


-- Q4: Home, Away, and Neutral Game Analysis
-- APEX Page 4: Home, Away, and Neutral Game Analysis
-- APEX URL: https://oracleapex.com/ords/r/tippie_msba/d1-women-s-basketball-performance-analysis/home-away-and-neutral-game-analysis?session=110030328506132
-- Primary Developer: Rynnie Sachdev
-- Purpose: Compare team win percentages and average
-- statistics across home, away, and neutral games.
-- Advanced SQL: CTE and CASE statements.

WITH location_games AS (
    SELECT
        t.team_display_name AS team_name,

        CASE
            WHEN g.neutral_site = 'TRUE' THEN 'Neutral'
            WHEN p.team_home_away = 'home' THEN 'Home'
            ELSE 'Away'
        END AS game_location,

        p.team_winner,
        p.team_score,
        p.assists,
        p.offensive_rebounds,
        p.defensive_rebounds,
        p.turnovers

    FROM performance p

    JOIN game g
        ON p.game_id = g.game_id

    JOIN teams t
        ON p.team_id = t.team_id

    WHERE g.season BETWEEN 2022 AND 2026
      AND p.team_winner IN ('TRUE', 'FALSE')
)

SELECT
    team_name,
    game_location,

    COUNT(*) AS games_played,

    SUM(
        CASE
            WHEN team_winner = 'TRUE' THEN 1
            ELSE 0
        END
    ) AS total_wins,

    ROUND(
        SUM(
            CASE
                WHEN team_winner = 'TRUE' THEN 1
                ELSE 0
            END
        ) * 100 / NULLIF(COUNT(*), 0),
        2
    ) AS win_percentage,

    ROUND(AVG(team_score), 2) AS avg_points,
    ROUND(AVG(assists), 2) AS avg_assists,

    ROUND(
        AVG(offensive_rebounds + defensive_rebounds),
        2
    ) AS avg_rebounds,

    ROUND(AVG(turnovers), 2) AS avg_turnovers

FROM location_games

GROUP BY
    team_name,
    game_location

ORDER BY
    team_name,
    game_location;


-- Q5: Conference Rebounding Margin Analysis
-- APEX Page 16: Conference Rebounding Margin Analysis
-- APEX URL: https://oracleapex.com/ords/r/tippie_msba/d1-women-s-basketball-performance-analysis/conference-comparison?session=110030328506132
-- Primary Developer: Hana Bui
-- Purpose: Compare average rebounding margins between
-- wins and losses across conferences.
-- Advanced SQL: Self-join, CTE, and CASE statement.

-- Question 5: Chart Query

WITH rebound_results AS (
    SELECT
        c.conference_name,

        CASE
            WHEN p.team_winner = 'TRUE' THEN 'Win'
            ELSE 'Loss'
        END AS game_result,

        (
            (p.offensive_rebounds + p.defensive_rebounds)
            -
            (opp.offensive_rebounds + opp.defensive_rebounds)
        ) AS rebound_margin

    FROM performance p

    JOIN performance opp
        ON opp.game_id = p.game_id
       AND opp.team_id = p.opponent_team_id

    JOIN game g
        ON g.game_id = p.game_id

    JOIN team_season ts
        ON ts.team_id = p.team_id
       AND ts.season = g.season

    JOIN conference c
        ON c.conference_id = ts.conference_id
)

SELECT
    conference_name,
    game_result,
    ROUND(AVG(rebound_margin), 2) AS avg_rebound_margin

FROM rebound_results

GROUP BY
    conference_name,
    game_result

ORDER BY
    conference_name,
    game_result;


-- Question 5: Report Query

WITH rebound_results AS (
    SELECT
        c.conference_name,
        g.season,
        p.team_id,
        p.game_id,

        CASE
            WHEN p.team_winner = 'TRUE' THEN 'Win'
            ELSE 'Loss'
        END AS game_result,

        (
            (p.offensive_rebounds + p.defensive_rebounds)
            -
            (opp.offensive_rebounds + opp.defensive_rebounds)
        ) AS rebound_margin

    FROM PERFORMANCE p

    JOIN PERFORMANCE opp
        ON opp.game_id = p.game_id
       AND opp.team_id = p.opponent_team_id

    JOIN GAME g
        ON g.game_id = p.game_id

    JOIN TEAM_SEASON ts
        ON ts.team_id = p.team_id
       AND ts.season = g.season

    JOIN CONFERENCE c
        ON c.conference_id = ts.conference_id
)

SELECT
    conference_name,
    season,
    game_result,
    ROUND(AVG(rebound_margin), 2) AS avg_rebound_margin,
    COUNT(*) AS observations,
    COUNT(DISTINCT team_id) AS teams,
    COUNT(DISTINCT game_id) AS games

FROM rebound_results

GROUP BY
    conference_name,
    season,
    game_result

ORDER BY
    season,
    conference_name,
    game_result
