
drop table mydatabase.dados_in_the_house_cenipa_depara
create table mydatabase.dados_in_the_house_cenipa_depara as(
select distinct
occurrence_code,
regexp_replace(
    lower(aircraft_type),
    '(^| )(.)',
    x -> x[1] || upper(x[2])
) AS aircraft_type_title,
regexp_replace(
    lower(aircraft_manufacturer),
    '(^| )(.)',
    x -> x[1] || upper(x[2])
) AS aircraft_manufacturer_title,
aircraft_model,
regexp_replace(
    lower(engine_type),
    '(^| )(.)',
    x -> x[1] || upper(x[2])
) AS engine_type_title,

regexp_replace(
    lower(engine_count),
    '(^| )(.)',
    x -> x[1] || upper(x[2])
) AS engine_count_title,

regexp_replace(
    lower(registration_segment),
    '(^| )(.)',
    x -> x[1] || upper(x[2])
) AS registration_segment_title,
	manufacture_year,seats_count
from mydatabase.dados_in_the_house_cenipa )