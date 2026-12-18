--
-- ILIKE pattern matching in a GB18030 database
--
-- In the C locale, ILIKE used a fast path (C_IMatchText) that advances and
-- case-folds one byte at a time, which is only correct for a single-byte
-- encoding: in GB18030 it could split a multibyte character, so a '_'
-- wildcard matched only part of a character instead of the whole thing.
--

SELECT current_database() AS datname \gset

CREATE DATABASE regression_ilike_gb18030 ENCODING 'GB18030'
  LOCALE_PROVIDER libc LOCALE 'C' TEMPLATE template0;
\c regression_ilike_gb18030
SET client_encoding = 'UTF8';

-- U+4E57 is 0x81 0x5C
SELECT convert_to(U&'\4E57', 'GB18030') AS gb18030_bytes;

-- a single '_' must match one whole character, not one byte of it
SELECT U&'\4E57' ILIKE '_' AS single_char_wildcard;
SELECT (U&'\4E57' || 'x') NOT ILIKE '_' AS two_chars_dont_match_one_wildcard;

-- plain ASCII ILIKE in the C locale must still work and still fold case
SELECT 'ABC' ILIKE 'abc' AS ascii_fold;
SELECT 'ABC' NOT ILIKE 'xyz' AS ascii_no_match;

\c :datname
DROP DATABASE regression_ilike_gb18030;
