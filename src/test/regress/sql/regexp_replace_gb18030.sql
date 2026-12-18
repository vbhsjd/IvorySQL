--
-- regexp_replace() replacement-text escape scanning in a GB18030 database
--
-- check_replace_text_has_escape() and appendStringInfoRegexpSubstr() found
-- the next '\' in the replacement text with memchr(), which can also match
-- a non-first byte of a multibyte character (GB18030's second byte can be
-- an ASCII '\').  A character followed by a digit could then be misread as
-- a "\<digit>" backreference.
--

SELECT current_database() AS datname \gset

CREATE DATABASE regression_regexp_replace_gb18030 ENCODING 'GB18030'
  LOCALE_PROVIDER libc LOCALE 'C' TEMPLATE template0;
\c regression_regexp_replace_gb18030
SET client_encoding = 'UTF8';

-- U+4E57 is 0x81 0x5C
SELECT convert_to(U&'\4E57', 'GB18030') AS gb18030_bytes;

-- the character followed by a literal digit must come through unchanged,
-- not be read as a "\1" backreference
SELECT regexp_replace('x', 'x', U&'\4E57' || '1') = (U&'\4E57' || '1') AS literal_digit_after_char;

-- a real backreference right after the character must still work
SELECT regexp_replace('ax', '(a)x', U&'\4E57' || '\1') = (U&'\4E57' || 'a') AS backref_after_char;

-- a real "\\" (literal backslash) right after the character must still work
SELECT regexp_replace('x', 'x', U&'\4E57' || '\\') = (U&'\4E57' || '\') AS literal_backslash_after_char;

\c :datname
DROP DATABASE regression_regexp_replace_gb18030;
