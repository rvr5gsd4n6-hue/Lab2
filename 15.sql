1.Выбрать все дисциплины, стандарт на которые был введен более 5 лет назад
SELECT *
FROM public."Disciplines"
WHERE "year_introduced" < EXTRACT(YEAR FROM CURRENT_DATE) - 5;

2.Выбрать дисциплины, которые читают преподаватели с почасовой оплатой.
SELECT DISTINCT
    d."discipline_id",
    d."name",
    d."description",
    d."year_introduced",
    CASE
        WHEN t."hourly_pay" > 0 THEN TRUE
        ELSE FALSE
    END AS "hourly_payment"
FROM public."Disciplines" d
JOIN public."Teaching_Load" t
ON d."discipline_id" = t."discipline_id"
WHERE (
    CASE
        WHEN t."hourly_pay" > 0 THEN TRUE
        ELSE FALSE
    END
) = TRUE;
3.оздать таблицу, содержащую данные 2 запроса с указанием описания и года введения
дисциплин согласно стандарту
DROP TABLE IF EXISTS public."Variant17";

SELECT DISTINCT
    d."discipline_id",
    d."name",
    d."description",
    d."year_introduced",
    CASE
        WHEN t."hourly_pay" > 0 THEN TRUE
        ELSE FALSE
    END AS "hourly_payment"
INTO public."Variant17"
FROM public."Disciplines" d
JOIN public."Teaching_Load" t
ON d."discipline_id" = t."discipline_id"
WHERE (
    CASE
        WHEN t."hourly_pay" > 0 THEN TRUE
        ELSE FALSE
    END
) = TRUE;
4.Добавить дисциплины, название которых состоит из нескольких слов и начинается со
слова «основы»
INSERT INTO public."Variant17"
SELECT
    d."discipline_id",
    d."name",
    d."description",
    d."year_introduced"
FROM public."Disciplines" d
WHERE d."name" ILIKE 'Fundamentals %'
AND NOT EXISTS (
    SELECT 1
    FROM public."Variant17" v
    WHERE v."discipline_id" = d."discipline_id"
);
5.В созданной таблице изменить год введения на 2009 всем дисциплинам с четным
кодом.
UPDATE public."Variant17"
SET "year_introduced" = 2009
WHERE "discipline_id" % 2 = 0;
6.Удалить из созданной таблицы записи для всех дисциплин, в названии которых
встречается слово «математика».
DELETE FROM public."Variant17"
WHERE "name" ILIKE '%mathematics%';
7.Посчитать количество вводимых дисциплин за каждые 5 лет, начиная с 1990 года.
WITH periods AS (
    SELECT generate_series(
        1990,
        1990 + (
            (MAX("year_introduced") - 1990) / 5
        ) * 5,
        5
    ) AS period_start
    FROM public."Disciplines"
),
counts AS (
    SELECT
        1990 + (("year_introduced" - 1990) / 5) * 5 AS period_start,
        COUNT(*) AS discipline_count
    FROM public."Disciplines"
    WHERE "year_introduced" >= 1990
    GROUP BY 1
)
SELECT
    p.period_start,
    p.period_start + 4 AS period_end,
    COALESCE(c.discipline_count, 0) AS discipline_count
FROM periods p
LEFT JOIN counts c
ON p.period_start = c.period_start
ORDER BY p.period_start;
