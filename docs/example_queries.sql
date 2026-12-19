-- 2024 area sheet including missing and below-precision values.
SELECT c.country, o.value AS area_ha, o.state, o.flag
FROM crop_observation o JOIN country c USING(country_code)
WHERE crop_code='V2600' AND year=2024 AND measure='area'
ORDER BY o.value DESC NULLS LAST;
-- Report numeric coverage by crop.
SELECT d.crop, COUNT(o.value) AS reporting_members, COUNT(*) AS expected_members
FROM crop_observation o JOIN crop d USING(crop_code)
WHERE o.year=2024 AND o.measure='area' GROUP BY o.crop_code
ORDER BY reporting_members ASC;
-- Separate national sales context (never joined to crop observations).
SELECT c.country, p.year, d.category, p.value_kg, p.flag, p.state
FROM pesticide_sale p JOIN country c USING(country_code)
JOIN pesticide_category d USING(category_code)
WHERE p.country_code='DE' AND p.category_code='I' ORDER BY p.year;
