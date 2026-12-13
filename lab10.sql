DROP TABLE PRACOWNICY cascade constraints;
DROP TABLE ZESPOLY cascade constraints;
DROP TABLE ETATY cascade constraints;

CREATE TABLE ZESPOLY
	(ID_ZESP NUMBER(4) CONSTRAINT PK_ZESP PRIMARY KEY,
	NAZWA VARCHAR2(20),
	ADRES VARCHAR2(20) );

CREATE TABLE ETATY
      ( NAZWA VARCHAR2(10) CONSTRAINT PK_ETAT PRIMARY KEY,
	PLACA_MIN NUMBER(6,2),
	PLACA_MAX NUMBER(6,2));

CREATE TABLE PRACOWNICY
       (ID_PRAC NUMBER(6) CONSTRAINT PK_PRAC PRIMARY KEY,
	NAZWISKO VARCHAR2(15),
	ETAT VARCHAR2(10) CONSTRAINT FK_ETAT REFERENCES ETATY(NAZWA),
	ID_SZEFA NUMBER(6) CONSTRAINT FK_ID_SZEFA REFERENCES PRACOWNICY(ID_PRAC),
	ZATRUDNIONY DATE,
	PLACA_POD NUMBER(6,2) CONSTRAINT MIN_PLACA_POD CHECK(PLACA_POD>100),
	PLACA_DOD NUMBER(6,2),
	ID_ZESP NUMBER(4) CONSTRAINT FK_ID_ZESP REFERENCES ZESPOLY(ID_ZESP));

INSERT INTO ZESPOLY VALUES (10,'ADMINISTRACJA',      'PIOTROWO 3A');
INSERT INTO ZESPOLY VALUES (20,'SYSTEMY ROZPROSZONE','PIOTROWO 3A');
INSERT INTO ZESPOLY VALUES (30,'SYSTEMY EKSPERCKIE', 'STRZELECKA 14');
INSERT INTO ZESPOLY VALUES (40,'ALGORYTMY',          'WLODKOWICA 16');
INSERT INTO ZESPOLY VALUES (50,'BADANIA OPERACYJNE', 'MIELZYNSKIEGO 30');

INSERT INTO ETATY VALUES ('PROFESOR'  ,800.00,1500.00);
INSERT INTO ETATY VALUES ('ADIUNKT'   ,510.00, 750.00);
INSERT INTO ETATY VALUES ('ASYSTENT'  ,300.00, 500.00);
INSERT INTO ETATY VALUES ('STAZYSTA'  ,150.00, 250.00);
INSERT INTO ETATY VALUES ('SEKRETARKA',270.00, 450.00);
INSERT INTO ETATY VALUES ('DYREKTOR' ,1280.00,2100.00);
 
INSERT INTO PRACOWNICY VALUES (100,'WEGLARZ'    ,'DYREKTOR'  ,NULL,to_date('01-01-1968','DD-MM-YYYY'),1730.00,420.50,10);
INSERT INTO PRACOWNICY VALUES (110,'BLAZEWICZ'  ,'PROFESOR'  ,100 ,to_date('01-05-1973','DD-MM-YYYY'),1350.00,210.00,40);
INSERT INTO PRACOWNICY VALUES (120,'SLOWINSKI'  ,'PROFESOR'  ,100 ,to_date('01-09-1977','DD-MM-YYYY'),1070.00,  NULL,30);
INSERT INTO PRACOWNICY VALUES (130,'BRZEZINSKI' ,'PROFESOR'  ,100 ,to_date('01-07-1968','DD-MM-YYYY'), 960.00,  NULL,20);
INSERT INTO PRACOWNICY VALUES (140,'MORZY'      ,'PROFESOR'  ,130 ,to_date('15-09-1975','DD-MM-YYYY'), 830.00,105.00,20);
INSERT INTO PRACOWNICY VALUES (150,'KROLIKOWSKI','ADIUNKT'   ,130 ,to_date('01-09-1977','DD-MM-YYYY'), 645.50,  NULL,20);
INSERT INTO PRACOWNICY VALUES (160,'KOSZLAJDA'  ,'ADIUNKT'   ,130 ,to_date('01-03-1985','DD-MM-YYYY'), 590.00,  NULL,20);
INSERT INTO PRACOWNICY VALUES (170,'JEZIERSKI'  ,'ASYSTENT'  ,130 ,to_date('01-10-1992','DD-MM-YYYY'), 439.70, 80.50,20);
INSERT INTO PRACOWNICY VALUES (190,'MATYSIAK'   ,'ASYSTENT'  ,140 ,to_date('01-09-1993','DD-MM-YYYY'), 371.00,  NULL,20);
INSERT INTO PRACOWNICY VALUES (180,'MAREK'      ,'SEKRETARKA',100 ,to_date('20-02-1985','DD-MM-YYYY'), 410.20,  NULL,10);
INSERT INTO PRACOWNICY VALUES (200,'ZAKRZEWICZ' ,'STAZYSTA'  ,140 ,to_date('15-07-1994','DD-MM-YYYY'), 208.00,  NULL,30);
INSERT INTO PRACOWNICY VALUES (210,'BIALY'      ,'STAZYSTA'  ,130 ,to_date('15-10-1993','DD-MM-YYYY'), 250.00,170.60,30);
INSERT INTO PRACOWNICY VALUES (220,'KONOPKA'    ,'ASYSTENT'  ,110 ,to_date('01-10-1993','DD-MM-YYYY'), 480.00,  NULL,20);
INSERT INTO PRACOWNICY VALUES (230,'HAPKE'      ,'ASYSTENT'  ,120 ,to_date('01-09-1992','DD-MM-YYYY'), 480.00, 90.00,30);
 

COMMIT;



-- zad. 1
SELECT JSON_OBJECT(
    'idZesp' VALUE id_zesp,
    'nazwa' VALUE INITCAP(nazwa),
    'adres' VALUE INITCAP(adres)
    RETURNING JSON
) 
FROM zespoly;

-- zad. 2a
SELECT JSON_OBJECT(
    'idPrac' VALUE id_prac,
    'nazwisko' VALUE INITCAP(nazwisko),
    'etat' VALUE LOWER(etat),
    'placaPod' VALUE placa_pod,
    'placaDod' VALUE placa_dod
    NULL ON NULL
    RETURNING JSON
) 
FROM pracownicy
WHERE id_zesp = 10;

-- zad. 2b
SELECT JSON_OBJECT(
    'idPrac' VALUE id_prac,
    'nazwisko' VALUE INITCAP(nazwisko),
    'etat' VALUE LOWER(etat),
    'placaPod' VALUE placa_pod,
    'placaDod' VALUE placa_dod
    ABSENT ON NULL
    RETURNING JSON
)
FROM pracownicy
WHERE id_zesp = 10;

-- wariant a zawiera klucz "placaDod": null, a dla wariantu b klucz "placaDod" w ogóle nie pojawia się w obiekcie JSON;

-- zad. 3a
SELECT JSON_ARRAYAGG(
    INITCAP(nazwisko) 
    ORDER BY id_prac 
    RETURNING JSON
)
FROM pracownicy
WHERE id_zesp = 10;

-- zad. 3b
SELECT JSON_ARRAYAGG(
    JSON_OBJECT(
        'idPrac' VALUE id_prac,
        'nazwisko' VALUE INITCAP(nazwisko),
        'etat' VALUE LOWER(etat),
        'placaPod' VALUE placa_pod,
        'placaDod' VALUE placa_dod
        ABSENT ON NULL
        RETURNING JSON
    )
    ORDER BY id_prac
    RETURNING JSON
)
FROM pracownicy
WHERE id_zesp = 10;

-- zad. 4
SELECT JSON_OBJECT(
    'idZesp' VALUE z.id_zesp,
    'nazwa' VALUE INITCAP(z.nazwa),
    'adres' VALUE INITCAP(z.adres),
    'pracownicy' VALUE COALESCE(
        JSON_ARRAYAGG(
            JSON_OBJECT(
                'idPrac' VALUE p.id_prac,
                'nazwisko' VALUE INITCAP(p.nazwisko),
                'etat' VALUE LOWER(p.etat),
                'placaPod' VALUE p.placa_pod,
                'placaDod' VALUE p.placa_dod
                ABSENT ON NULL
                RETURNING JSON
            )
            ORDER BY p.id_prac
            RETURNING JSON
        ),
        JSON_ARRAY(RETURNING JSON)
    )
    RETURNING JSON
)
FROM zespoly z
LEFT JOIN pracownicy p ON z.id_zesp = p.id_zesp
GROUP BY z.id_zesp, z.nazwa, z.adres
ORDER BY z.id_zesp;

-- zad. 5
CREATE TABLE zespoly_json (
    id NUMBER(4) PRIMARY KEY,
    dane JSON NOT NULL
);

-- zad. 6
INSERT INTO zespoly_json (id, dane)
SELECT 
    z.id_zesp,
    JSON_OBJECT(
        'idZesp' VALUE z.id_zesp,
        'nazwa' VALUE INITCAP(z.nazwa),
        'adres' VALUE INITCAP(z.adres),
        'pracownicy' VALUE COALESCE(
            JSON_ARRAYAGG(
                JSON_OBJECT(
                    'idPrac' VALUE p.id_prac,
                    'nazwisko' VALUE INITCAP(p.nazwisko),
                    'etat' VALUE LOWER(p.etat),
                    'placaPod' VALUE p.placa_pod,
                    'placaDod' VALUE p.placa_dod
                    ABSENT ON NULL
                    RETURNING JSON
                )
                ORDER BY p.id_prac
                RETURNING JSON
            ),
            JSON_ARRAY(RETURNING JSON)
        )
        RETURNING JSON
    )
FROM zespoly z
LEFT JOIN pracownicy p ON z.id_zesp = p.id_zesp
GROUP BY z.id_zesp, z.nazwa, z.adres;

COMMIT;

-- zad. 7a
SELECT 
    JSON_VALUE(dane, '$.nazwa'),
    JSON_VALUE(dane, '$.adres'),
    JSON_QUERY(dane, '$.pracownicy')
FROM zespoly_json;

-- zad. 7b
SELECT 
    id,
    JSON_QUERY(dane, '$.pracownicy[0]'),
    JSON_VALUE(dane, '$.pracownicy[0].nazwisko')
FROM zespoly_json
WHERE id IN (10, 50);

-- zad 7c
SELECT 
    id,
    JSON_VALUE(dane, '$.nazwa'),
    JSON_VALUE(dane, '$.pracownicy[0].placaPod' RETURNING NUMBER)
FROM zespoly_json
WHERE JSON_VALUE(dane, '$.pracownicy[0].placaPod' RETURNING NUMBER) > 1000;

-- zad. 8a 
SELECT id, JSON_VALUE(dane, '$.nazwa')
FROM zespoly_json
WHERE JSON_EXISTS(dane, '$.pracownicy[*].placaDod');

-- zad. 8b 
SELECT id, JSON_VALUE(dane, '$.nazwa')
FROM zespoly_json
WHERE JSON_EXISTS(dane, '$.pracownicy[*]?(@.nazwisko == "Marek")');

-- zad. 8c
SELECT id, JSON_VALUE(dane, '$.nazwa')
FROM zespoly_json
WHERE JSON_EXISTS(dane, '$.pracownicy[1]');

-- zad. 8d
SELECT id, JSON_VALUE(dane, '$.nazwa')
FROM zespoly_json
WHERE JSON_EXISTS(dane, '$.pracownicy[*]?(@.etat == "profesor" && @.placaPod > 1000)');

-- zad. 9a
SELECT jt.*
FROM zespoly_json z,
     JSON_TABLE(
         z.dane, '$'
         COLUMNS (
             id_zesp NUMBER(4) PATH '$.idZesp',
             nazwa VARCHAR2(30) PATH '$.nazwa',
             adres VARCHAR2(30) PATH '$.adres',
             pracownicy CLOB FORMAT JSON PATH '$.pracownicy'
         )
     ) jt;

-- zad. 9b
SELECT z.id AS id_zesp, jt.*
FROM zespoly_json z,
     JSON_TABLE(
         z.dane, '$.pracownicy[*]'
         COLUMNS (
             id_prac NUMBER(6) PATH '$.idPrac',
             nazwisko VARCHAR2(20) PATH '$.nazwisko',
             etat VARCHAR2(15) PATH '$.etat',
             placa_pod NUMBER(6,2) PATH '$.placaPod',
             placa_dod NUMBER(6,2) PATH '$.placaDod'
         )
     ) jt;

-- zad. 9c
SELECT 
    jt.etat, 
    COUNT(*) AS liczba_pracownikow
FROM zespoly_json z,
     JSON_TABLE(
         z.dane, '$.pracownicy[*]'
         COLUMNS (
             etat VARCHAR2(15) PATH '$.etat'
         )
     ) jt
GROUP BY jt.etat
ORDER BY liczba_pracownikow DESC, jt.etat ASC;

-- zad. 10
SELECT z.id AS id_zesp, jt.*
FROM zespoly_json z,
     JSON_TABLE(
         z.dane, '$'
         COLUMNS (
             nazwa_zesp VARCHAR2(30) PATH '$.nazwa',
             NESTED PATH '$.pracownicy[*]'
             COLUMNS (
                 id_prac NUMBER(6) PATH '$.idPrac',
                 nazwisko VARCHAR2(20) PATH '$.nazwisko',
                 etat VARCHAR2(15) PATH '$.etat',
                 placa_pod NUMBER(6,2) PATH '$.placaPod',
                 placa_dod NUMBER(6,2) PATH '$.placaDod'
             )
         )
     ) jt;

-- zad. 11
SELECT z.id AS id_zesp, jt.*
FROM zespoly_json z,
     JSON_TABLE(
         z.dane, '$'
         COLUMNS (
             nazwa_zesp VARCHAR2(30) PATH '$.nazwa',
             NESTED PATH '$.pracownicy[*]'
             COLUMNS (
                 nr_pozycji FOR ORDINALITY,
                 id_prac NUMBER(6) PATH '$.idPrac',
                 nazwisko VARCHAR2(20) PATH '$.nazwisko',
                 etat VARCHAR2(15) PATH '$.etat',
                 placa_pod NUMBER(6,2) PATH '$.placaPod',
                 placa_dod NUMBER(6,2) PATH '$.placaDod'
             )
         )
     ) jt
ORDER BY z.id, jt.nr_pozycji;

-- zad. 12
SELECT z.id AS id_zesp, jt.*
FROM zespoly_json z,
     JSON_TABLE(
         z.dane, '$'
         COLUMNS (
             nazwa_zesp   VARCHAR2(30) PATH '$.nazwa',
             NESTED PATH '$.pracownicy[*]'
             COLUMNS (
                 nr_pozycji FOR ORDINALITY,
                 id_prac NUMBER(6) PATH '$.idPrac',
                 nazwisko VARCHAR2(20) PATH '$.nazwisko',
                 etat VARCHAR2(15) PATH '$.etat',
                 placa_pod NUMBER(6,2) PATH '$.placaPod',
                 placa_dod NUMBER(6,2) PATH '$.placaDod',
                 ma_place_dod VARCHAR2(5) EXISTS PATH '$.placaDod'
             )
         )
     ) jt
ORDER BY z.id, jt.nr_pozycji;

-- zad. 13
SELECT 
    id,
    JSON_QUERY(
        dane, '$.pracownicy[*].nazwisko' 
        WITH WRAPPER 
        EMPTY ARRAY ON EMPTY
    ) AS nazwiska
FROM zespoly_json;

-- zad. 14
SELECT JSON_VALUE(
    dane, '$.pracownicy[1].placaDod' 
    RETURNING NUMBER
) AS placa_dod
FROM zespoly_json
WHERE id = 10;

-- zad. 15a 
SELECT JSON_VALUE(
    dane, '$.pracownicy[1].placaDod' 
    RETURNING NUMBER 
    ERROR ON ERROR
) AS placa_dod
FROM zespoly_json
WHERE id = 10;

-- zad. 15b
SELECT JSON_VALUE(
    dane, '$.pracownicy[1].placaDod' 
    RETURNING NUMBER 
    NULL ON ERROR
) AS placa_dod
FROM zespoly_json
WHERE id = 10;

-- zad. 15c
SELECT JSON_VALUE(
    dane, '$.pracownicy[1].placaDod' 
    RETURNING NUMBER 
    ERROR ON ERROR 
    NULL ON EMPTY
) AS placa_dod
FROM zespoly_json
WHERE id = 10;

-- zad. 15d
SELECT JSON_VALUE(
    dane, '$.pracownicy[1].placaDod' 
    RETURNING NUMBER 
    ERROR ON ERROR 
    DEFAULT 0 ON EMPTY
) AS placa_dod
FROM zespoly_json
WHERE id = 10;

-- zad. 16
SELECT JSON_SERIALIZE(dane RETURNING CLOB PRETTY)
FROM zespoly_json
WHERE id = 10;

-- zad. 17
WITH dokumenty AS (
    SELECT JSON_SERIALIZE(dane RETURNING CLOB PRETTY)
    FROM zespoly_json
    WHERE id = 10
)
SELECT * 
FROM dokumenty;

-- zad. 18
WITH dokumenty AS (
    SELECT JSON_SERIALIZE(dane RETURNING CLOB PRETTY) AS dokument_tekstowy
    FROM zespoly_json
    WHERE id = 10
)
SELECT * 
FROM dokumenty
WHERE dokument_tekstowy IS JSON STRICT;

-- zad. 19
WITH dokumenty AS (
    SELECT JSON_SERIALIZE(dane RETURNING CLOB PRETTY) AS dokument_tekstowy
    FROM zespoly_json
    WHERE id = 10
)
SELECT 
    JSON_VALUE(JSON(dokument_tekstowy), '$.idZesp' RETURNING NUMBER)
FROM dokumenty
WHERE dokument_tekstowy IS JSON STRICT;
