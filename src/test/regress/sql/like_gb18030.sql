--
-- LIKE pattern matching in a GB18030 database
--
-- The second byte of a two-byte GB18030 character can be an ASCII byte,
-- including '\', '%' and '_' (U+4E57 is 0x81 0x5C).  Both the execution-time
-- matcher and the planner's fixed-prefix extraction must treat such a
-- character as a whole, not byte-at-a-time.
--

SELECT current_database() AS datname \gset

CREATE DATABASE regression_like_gb18030 ENCODING 'GB18030'
  LOCALE_PROVIDER libc LOCALE 'C' TEMPLATE template0;
\c regression_like_gb18030
SET client_encoding = 'UTF8';

-- U+4E57 is 0x81 0x5C
SELECT convert_to(U&'\4E57', 'GB18030') AS gb18030_bytes;

-- execution-time matching: the trailing '\' byte must not be read as an
-- escape introducer, and the character must not be split by '%'/'_'
SELECT U&'\4E57' LIKE U&'\4E57' AS plain_match;
SELECT (U&'\4E57' || 'abc') LIKE (U&'\4E57' || '%') AS prefix_wildcard;
SELECT U&'\4E57' LIKE '_' AS single_char_wildcard;
SELECT U&'\4E57' NOT LIKE 'x' AS no_false_match;
SELECT (U&'\4E57' || 'x') NOT LIKE U&'\4E57' AS no_short_match;

-- planner's fixed-prefix extraction (used for index range scans) must keep
-- the whole character in the prefix instead of splitting it
CREATE TABLE like_gb18030_t (a text);
INSERT INTO like_gb18030_t VALUES (U&'\4E57' || 'x'), ('other');
CREATE INDEX ON like_gb18030_t (a);
SET enable_seqscan = off;
SELECT a FROM like_gb18030_t WHERE a LIKE (U&'\4E57' || '%') ORDER BY a;
RESET enable_seqscan;

\c :datname
DROP DATABASE regression_like_gb18030;
