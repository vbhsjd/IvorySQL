--
-- unistr() in a GB18030 database
--
-- unistr() copied a plain (non-escape) character one byte at a time.  In
-- GB18030, a two-byte character's second byte can be an ASCII '\', so
-- copying only its first byte left that second byte to be misread as the
-- start of a new escape sequence on the next loop iteration.
--

SELECT current_database() AS datname \gset

CREATE DATABASE regression_unistr_gb18030 ENCODING 'GB18030'
  LOCALE_PROVIDER libc LOCALE 'C' TEMPLATE template0;
\c regression_unistr_gb18030
SET client_encoding = 'UTF8';

-- U+4E57 is 0x81 0x5C
SELECT convert_to(U&'\4E57', 'GB18030') AS gb18030_bytes;

-- a plain (already-decoded) occurrence of the character, followed by more
-- text, must not raise "invalid Unicode escape"
SELECT unistr(U&'\4E57' || 'x') = (U&'\4E57' || 'x') AS plain_char_then_text;
SELECT unistr(U&'\4E57' || U&'\4E57') = (U&'\4E57' || U&'\4E57') AS two_chars_in_a_row;

-- a real escape right after the character must still be recognized
SELECT unistr(U&'\4E57' || '\4e57') = (U&'\4E57' || U&'\4E57') AS escape_after_char;

\c :datname
DROP DATABASE regression_unistr_gb18030;
