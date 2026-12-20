CREATE TABLE test (a INTEGER, b INTEGER, t TIMESTAMP TIME INDEX);

INSERT INTO test VALUES (11, 22, 1), (13, 22, 2), (11, 21, 3), (11, 22, 4);

SELECT DISTINCT a, b FROM test ORDER BY a, b;

SELECT DISTINCT test.a, b FROM test ORDER BY a, b;

SELECT DISTINCT a FROM test ORDER BY a;

SELECT DISTINCT b FROM test ORDER BY b;

SELECT DISTINCT a, SUM(B) FROM test GROUP BY a ORDER BY a;

SELECT DISTINCT MAX(b) FROM test GROUP BY a;

SELECT DISTINCT CASE WHEN a > 11 THEN 11 ELSE a END FROM test;

SELECT DISTINCT ON (a) * FROM test ORDER BY a, t DESC;

-- SQLNESS REPLACE (metrics.*) REDACTED
-- SQLNESS REPLACE (RoundRobinBatch.*) REDACTED
-- SQLNESS REPLACE (Hash.*) REDACTED
-- SQLNESS REPLACE (-+) -
-- SQLNESS REPLACE (\s\s+) _
-- SQLNESS REPLACE (peers.*) REDACTED
-- SQLNESS REPLACE region=\d+\(\d+,\s+\d+\) region=REDACTED
-- SQLNESS REPLACE \\?"(dyn_filters|time_range|file_summary|max_part_range)\\?":.* "$1":REDACTED
EXPLAIN ANALYZE SELECT DISTINCT a FROM test ORDER BY a;

-- SQLNESS REPLACE (metrics.*) REDACTED
-- SQLNESS REPLACE (RoundRobinBatch.*) REDACTED
-- SQLNESS REPLACE (Hash.*) REDACTED
-- SQLNESS REPLACE (-+) -
-- SQLNESS REPLACE (\s\s+) _
-- SQLNESS REPLACE (peers.*) REDACTED
-- SQLNESS REPLACE region=\d+\(\d+,\s+\d+\) region=REDACTED
-- SQLNESS REPLACE \\?"(dyn_filters|time_range|file_summary|max_part_range)\\?":.* "$1":REDACTED
EXPLAIN ANALYZE SELECT DISTINCT a, b FROM test ORDER BY a;

DROP TABLE test;

CREATE TABLE test (a INTEGER, b INTEGER, t TIMESTAMP TIME INDEX, PRIMARY KEY(a))
PARTITION ON COLUMNS(a) (
    a <= 10,
    a > 10,
);

INSERT INTO test VALUES (1, 22, 1), (1, 21, 2), (100, 21, 3), (100, 22, 4);

SELECT DISTINCT a, b FROM test ORDER BY a, b;

-- SQLNESS REPLACE (metrics.*) REDACTED
-- SQLNESS REPLACE (RoundRobinBatch.*) REDACTED
-- SQLNESS REPLACE (Hash.*) REDACTED
-- SQLNESS REPLACE (-+) -
-- SQLNESS REPLACE (\s\s+) _
-- SQLNESS REPLACE (peers.*) REDACTED
-- SQLNESS REPLACE region=\d+\(\d+,\s+\d+\) region=REDACTED
-- SQLNESS REPLACE \\?"(dyn_filters|time_range|file_summary|max_part_range)\\?":.* "$1":REDACTED
EXPLAIN ANALYZE SELECT DISTINCT a FROM test ORDER BY a;

-- SQLNESS REPLACE (metrics.*) REDACTED
-- SQLNESS REPLACE (RoundRobinBatch.*) REDACTED
-- SQLNESS REPLACE (Hash.*) REDACTED
-- SQLNESS REPLACE (-+) -
-- SQLNESS REPLACE (\s\s+) _
-- SQLNESS REPLACE (peers.*) REDACTED
-- SQLNESS REPLACE region=\d+\(\d+,\s+\d+\) region=REDACTED
-- SQLNESS REPLACE \\?"(dyn_filters|time_range|file_summary|max_part_range)\\?":.* "$1":REDACTED
EXPLAIN ANALYZE SELECT DISTINCT a, b FROM test ORDER BY a;

-- Give the partitions different maxima and make the latest value distinct from both.
INSERT INTO test VALUES (100, 23, 5), (100, 20, 6);

SELECT DISTINCT a, (SELECT MAX(b) FROM test) AS max_b FROM test ORDER BY a;

SELECT DISTINCT ON (a) a, b, (SELECT MAX(b) FROM test) AS max_b
FROM test ORDER BY a, max_b DESC, t DESC;

SELECT DISTINCT ON (a) a, b,
    b + (SELECT MAX(b) FROM test WHERE a IN (SELECT a FROM test)) AS score
FROM test ORDER BY a, score DESC, t DESC;

-- Subtracting a reverses the order of the groups.
SELECT DISTINCT ON (k) a, b,
    (SELECT MAX(b) FROM test WHERE a IN (SELECT a FROM test)) - a AS k
FROM test ORDER BY k DESC, t DESC;

SELECT DISTINCT ON (a) a, b, (SELECT b FROM test ORDER BY t DESC LIMIT 1) AS latest_b
FROM test ORDER BY a DESC, t DESC;

DROP TABLE test;
