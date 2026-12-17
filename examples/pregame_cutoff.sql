-- Total Runs Lab | Synthetic point-in-time join demo for MySQL 8+ or SQLite 3.25+
-- Run as one query. All three checks should PASS. No tables are modified.
-- Times use the same date and timezone. Each game has one pitcher in this fixture.
WITH snapshots(game_id, snapshot_id, observed_at, available_at) AS (
  SELECT 1, 101, '08:30', '08:40' UNION ALL
  SELECT 1, 102, '08:55', '09:05' UNION ALL
  SELECT 2, 201, '08:50', '09:10'
), cases(test_id, game_id, cutoff, expected_id) AS (
  SELECT 'Late update excluded', 1, '09:00', 101 UNION ALL
  SELECT 'Exact cutoff included', 1, '09:05', 102 UNION ALL
  SELECT 'No eligible record', 2, '09:00', NULL
), ranked AS (
  SELECT c.*, s.snapshot_id,
         ROW_NUMBER() OVER (PARTITION BY c.test_id
           ORDER BY s.observed_at DESC, s.available_at DESC, s.snapshot_id DESC) AS rn
  FROM cases c LEFT JOIN snapshots s
    ON s.game_id = c.game_id
   AND s.observed_at <= c.cutoff
   AND s.available_at <= c.cutoff
)
SELECT test_id, cutoff, expected_id, snapshot_id AS actual_id,
       CASE WHEN expected_id = snapshot_id OR (expected_id IS NULL AND snapshot_id IS NULL)
            THEN 'PASS' ELSE 'FAIL' END AS result
FROM ranked WHERE rn = 1 ORDER BY test_id;
