1.
SELECT *
FROM public."Disciplines"
WHERE "year_introduced" < EXTRACT(YEAR FROM CURRENT_DATE) - 5;

2.
SELECT DISTINCT d.*
FROM public."Disciplines" d
JOIN public."Teaching_Load" t
ON d."discipline_id" = t."discipline_id"
WHERE t."hourly_pay" > 0;
3.
DROP TABLE IF EXISTS public."Variant17";

CREATE TABLE public."Variant17" AS
SELECT DISTINCT
    d."discipline_id",
    d."name",
    d."description",
    d."year_introduced"
FROM public."Disciplines" d
JOIN public."Teaching_Load" t
ON d."discipline_id" = t."discipline_id"
WHERE t."hourly_pay" > 0;
4.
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
5.
UPDATE public."Variant17"
SET "year_introduced" = 2009
WHERE "discipline_id" % 2 = 0;
6.
DELETE FROM public."Variant17"
WHERE "name" ILIKE '%mathematics%';
7.
SELECT
    1990 + (("year_introduced" - 1990) / 5) * 5 AS period_start,
    1994 + (("year_introduced" - 1990) / 5) * 5 AS period_end,
    COUNT(*) AS discipline_count
FROM public."Disciplines"
WHERE "year_introduced" >= 1990
GROUP BY 1, 2
ORDER BY 1;