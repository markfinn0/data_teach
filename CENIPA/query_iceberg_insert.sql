insert into mydatabase.dados_in_the_house_cenipa_db_comp select *,substring(replace(cast(date(
			date_parse(
				substring(occurrence_datetime, 1, 10),
				'%d/%m/%Y'
			)
		)as varchar),'-',''),1,4) as ano from mydatabase.dados_in_the_house_cenipa 
		
ALTER TABLE mydatabase.dados_in_the_house_cenipa_db_comp  DROP COLUMN recommending_body;


ALTER TABLE mydatabase.dados_in_the_house_cenipa_db_comp ADD COLUMNS (coluna_4 string)