with extracao as (
	select id,
		production_countries,
		budget,
		revenue,
		runtime,
		release_date,
		title,
		tagline,
		genres,
		vote_average,
		vote_count
	FROM mydatabase.dados_in_the_house_tmdb
	where status = 'Released'
),
extracao_chave_valor as (
select
 try(element_at(
        cast(json_parse(production_countries)
            AS array(row(iso_3166_1 varchar))
        ),
        cardinality(
            cast(json_parse(production_countries)
                AS array(row(iso_3166_1 varchar))
            )
        )
    ).iso_3166_1) AS pais_principal,
	array_join(
		transform(
			cast(
				json_parse(production_countries) AS array(row(iso_3166_1 varchar, name varchar))
			),
			x->x.iso_3166_1
		),
		', '
	) AS paises_producao,
	array_join(
		transform(
			cast(
				json_parse(genres) AS array(row(name varchar))
			),
			x->x.name
		),
		', '
	) AS generos,*
	from extracao
),
filmes_irrelevantes as (

select *,row_number()over(partition by title order by vote_count desc) as linha_unica from extracao_chave_valor

)

select 
title,
tagline,
concat(runtime,' minutos') as duracao,
pais_principal,
paises_producao,
generos,
case 
when cast(vote_count as bigint)>(select approx_percentile(cast(vote_count as bigint), 0.99) from filmes_irrelevantes) then 'BlockBuster'
when cast(vote_count as bigint)>(select approx_percentile(cast(vote_count as bigint), 0.90) from filmes_irrelevantes) then 'Famoso'else 'Não é muito comentado'end as flag_popularidade,
case when cast(revenue as bigint)>cast(budget as bigint) then 'Garantiu Bilheteria' else 'Flopado' end as flag_flop,
date_diff('year',try(date(release_date)),current_date)as Idade_filme_em_anos,
vote_average,

vote_count

from filmes_irrelevantes where linha_unica=1