-- Operator CONTAINS - Podstawy

-- zad. 1
CREATE TABLE cytaty AS 
SELECT * FROM ztpd.cytaty;

-- zad. 2
SELECT autor, tekst
FROM cytaty
WHERE LOWER(tekst) LIKE '%optymista%' AND LOWER(tekst) LIKE '%pesymista%';

-- zad. 3
CREATE INDEX cytaty_tekst_idx 
ON cytaty(tekst) 
INDEXTYPE IS CTXSYS.CONTEXT;

-- zad. 4
SELECT autor, tekst
FROM cytaty
WHERE CONTAINS(tekst, 'optymista AND pesymista') > 0;

-- zad. 5
SELECT autor, tekst
FROM cytaty
WHERE CONTAINS(tekst, 'pesymista NOT optymista') > 0;

-- zad. 6
SELECT autor, tekst
FROM cytaty
WHERE CONTAINS(tekst, 'NEAR((optymista, pesymista), 3)') > 0;

-- zad. 7
SELECT autor, tekst
FROM cytaty
WHERE CONTAINS(tekst, 'NEAR((optymista, pesymista), 10)') > 0;

-- zad. 8
SELECT autor, tekst
FROM cytaty
WHERE CONTAINS(tekst, 'życi%') > 0;

-- zad. 9
SELECT autor, tekst, SCORE(1)
FROM cytaty
WHERE CONTAINS(tekst, 'życi%', 1) > 0;

-- zad. 10
SELECT autor, tekst, SCORE(1)
FROM cytaty
WHERE CONTAINS(tekst, 'życi%', 1) > 0
ORDER BY SCORE(1) DESC
FETCH FIRST 1 ROW ONLY;

-- zad. 11
SELECT autor, tekst
FROM cytaty
WHERE CONTAINS(tekst, 'FUZZY(probelm)') > 0

-- zad. 12
INSERT INTO cytaty (id, autor, tekst)
VALUES (
    (SELECT COALESCE(MAX(id), 0) + 1 FROM cytaty),
    'Bertrand Russell', 
    'To smutne, że głupcy są tacy pewni siebie, a ludzie rozsądni tacy pełni wątpliwości.'
);

COMMIT;

-- zad. 13
SELECT autor, tekst
FROM cytaty
WHERE CONTAINS(tekst, 'głupcy') > 0;

-- zapytanie nie zwraca żadnego wiersza. Indeks typu CONTEXT (zad. 3) nie jest aktualizowany synchronicznie podczas operacji DML;

-- zad. 14
SELECT table_name 
FROM user_tables 
WHERE table_name LIKE 'DR$CYTATY_TEKST_IDX$%';

SELECT token_text 
FROM dr$cytaty_tekst_idx$i
ORDER BY token_text;

-- zad. 15
DROP INDEX cytaty_tekst_idx;

CREATE INDEX cytaty_tekst_idx 
ON cytaty(tekst) 
INDEXTYPE IS CTXSYS.CONTEXT;

-- zad. 16
SELECT token_text 
FROM dr$cytaty_tekst_idx$i 
WHERE token_text = 'GŁUPCY';

SELECT autor, tekst
FROM cytaty
WHERE CONTAINS(tekst, 'głupcy') > 0;

-- zad. 17
DROP INDEX cytaty_tekst_idx;
DROP TABLE cytaty PURGE;


-- Zaawansowane indeksowanie i wyszukiwanie

-- zad. 1
CREATE TABLE quotes AS 
SELECT * FROM ztpd.quotes;

-- zad. 2
CREATE INDEX quotes_text_idx 
ON quotes(text) 
INDEXTYPE IS CTXSYS.CONTEXT;

-- zad. 3
SELECT author, text FROM quotes WHERE CONTAINS(text, 'work') > 0;
SELECT author, text FROM quotes WHERE CONTAINS(text, '$work') > 0;
SELECT author, text FROM quotes WHERE CONTAINS(text, 'working') > 0;
SELECT author, text FROM quotes WHERE CONTAINS(text, '$working') > 0;

-- zad.4
SELECT author, text 
FROM quotes 
WHERE CONTAINS(text, 'it') > 0;
-- System nie zwrócił żadnych wyników. Słowo 'it' znajduje się na domyślnej angielskiej liście słów pomijanych (stoplist), dlatego podczas indeksowania zostało zignorowane;

-- zad. 5
SELECT spl_owner, spl_name, spl_count 
FROM ctx_stoplists;
--  DEFAULT_STOPLIST;

-- zad. 6
SELECT spw_word, spw_type 
FROM ctx_stopwords 
WHERE spw_stoplist = 'DEFAULT_STOPLIST'
ORDER BY spw_word;

-- zad. 7
DROP INDEX quotes_text_idx;

CREATE INDEX quotes_text_idx 
ON quotes(text) 
INDEXTYPE IS CTXSYS.CONTEXT 
PARAMETERS ('STOPLIST CTXSYS.EMPTY_STOPLIST');

-- zad. 8
SELECT author, text 
FROM quotes 
WHERE CONTAINS(text, 'it') > 0;
-- tak, tym razem system zwraca wynik;

-- zad. 9
SELECT author, text 
FROM quotes 
WHERE CONTAINS(text, 'fool AND humans') > 0;

-- zad. 10
SELECT author, text 
FROM quotes 
WHERE CONTAINS(text, 'fool AND computer') > 0;

-- zad. 11
SELECT author, text 
FROM quotes 
WHERE CONTAINS(text, '(fool AND humans) WITHIN SENTENCE') > 0;
-- Przy tworzeniu indeksu z domyślnymi ustawieniami używana jest grupa sekcji NULL_SECTION_GROUP, która nie rozpoznaje granic zdań ani akapitów;

-- zad. 12
DROP INDEX quotes_text_idx;

-- zad. 13
BEGIN
    CTX_DDL.CREATE_SECTION_GROUP('my_section_group', 'NULL_SECTION_GROUP');
    CTX_DDL.ADD_SPECIAL_SECTION('my_section_group', 'SENTENCE');
    CTX_DDL.ADD_SPECIAL_SECTION('my_section_group', 'PARAGRAPH');
END;
/

-- zad. 14
CREATE INDEX quotes_text_idx 
ON quotes(text) 
INDEXTYPE IS CTXSYS.CONTEXT 
PARAMETERS ('STOPLIST CTXSYS.EMPTY_STOPLIST SECTION GROUP my_section_group');

-- zad. 15
SELECT author, text 
FROM quotes 
WHERE CONTAINS(text, '(fool AND humans) WITHIN SENTENCE') > 0;

SELECT author, text 
FROM quotes 
WHERE CONTAINS(text, '(fool AND computer) WITHIN SENTENCE') > 0;

-- zad. 16
SELECT author, text 
FROM quotes 
WHERE CONTAINS(text, 'humans') > 0;
-- System zwrócił również cytaty zawierające 'non-humans'; BASIC_LEXER traktuje myślnik jako znak interpunkcyjny rozdzielający słowa (break character);

--zad. 17
 DROP INDEX quotes_text_idx;

BEGIN
    CTX_DDL.CREATE_PREFERENCE('my_lexer', 'BASIC_LEXER');
    CTX_DDL.SET_ATTRIBUTE('my_lexer', 'PRINTJOINS', '-');
END;
/

CREATE INDEX quotes_text_idx 
ON quotes(text) 
INDEXTYPE IS CTXSYS.CONTEXT 
PARAMETERS ('STOPLIST CTXSYS.EMPTY_STOPLIST SECTION GROUP my_section_group LEXER my_lexer');

-- zad. 18
SELECT author, text 
FROM quotes 
WHERE CONTAINS(text, 'humans') > 0;
-- Tym razem system nie zwraca cytatów zawierających wyłącznie 'non-humans';

-- zad. 19
SELECT author, text 
FROM quotes 
WHERE CONTAINS(text, 'non\-humans') > 0;

-- zad. 20
DROP TABLE quotes PURGE;

BEGIN
    CTX_DDL.DROP_PREFERENCE('my_lexer');
    CTX_DDL.DROP_SECTION_GROUP('my_section_group');
END;
/