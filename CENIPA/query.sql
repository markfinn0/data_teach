with extracao as (
	select occurrence_code,
		investigation_status,
		occurrence_classification,
		occurrence_datetime,
		report_publication_date,
		recommendation_submission_date,
		occurrence_city,
		occurrence_state,
		occurrence_country,
		occurrence_type,
		operation_phase,
		damage_level,
		total_fatalities,
		factor_area
	from mydatabase.dados_in_the_house_cenipa
	where investigation_status = 'FINALIZADA'
		or investigation_status = 'ATIVA'
),
tratamento_datas as (
	select try(
			date(
				date_parse(
					substring(recommendation_submission_date, 1, 10),
					'%d/%m/%Y'
				)
			)
		) as data_submissao_recomendacao,
		try(
			date(
				date_parse(
					substring(report_publication_date, 1, 10),
					'%d/%m/%Y'
				)
			)
		) as data_publicacao_report,
		date(
			date_parse(
				substring(occurrence_datetime, 1, 10),
				'%d/%m/%Y'
			)
		) as data_ocorrencia,
		concat(substring(occurrence_datetime, 12, 2), ':00') as hora_ocorrencia,
		*
	from extracao
),
tratamento_strings as (
	select regexp_replace(
			lower(occurrence_classification),
			'(^| )(.)',
			x->x [ 1 ] || upper(x [ 2 ])
		) as classificacao_acidente,
		regexp_replace(
			lower(factor_area),
			'(^| )(.)',
			x->x [ 1 ] || upper(x [ 2 ])
		) as fator_determinante,
		CASE
			WHEN trim(operation_phase) IN (
				'ESTACIONAMENTO',
				'TÁXI',
				'PUSHBACK',
				'OPERAÇÃO DE SOLO',
				'PARTIDA DO MOTOR'
			) THEN 'Solo'
			WHEN trim(operation_phase) IN (
				'DECOLAGEM',
				'DECOLAGEM VERTICAL',
				'SAÍDA IFR'
			) THEN 'Decolagem'
			WHEN trim(operation_phase) IN ('SUBIDA') THEN 'Subida'
			WHEN trim(operation_phase) = 'CRUZEIRO' THEN 'Cruzeiro'
			WHEN trim(operation_phase) IN (
				'DESCIDA',
				'DESCIDA DE EMERGÊNCIA',
				'DESCIDA DESCONTROLADA',
				'MUDANÇA DE NÍVEL OU ALTITUDE'
			) THEN 'Descida'
			WHEN trim(operation_phase) IN (
				'APROXIMAÇÃO FINAL',
				'RETA FINAL',
				'PROCEDIMENTO DE APROXIMAÇÃO IFR',
				'ESPERA',
				'CIRCUITO DE TRÁFEGO'
			) THEN 'Aproximação'
			WHEN trim(operation_phase) IN (
				'POUSO',
				'CORRIDA APÓS POUSO',
				'ARREMETIDA NO SOLO',
				'ARREMETIDA NO AR'
			) THEN 'Pouso'
			WHEN trim(operation_phase) IN ('PAIRADO') THEN 'Pairado (Helicóptero)'
			WHEN trim(operation_phase) IN ('EMPREGO MILITAR', 'ESPECIALIZADA') THEN 'Operação Especial'
			WHEN trim(operation_phase) = 'INDETERMINADA' THEN 'Indeterminado' ELSE 'Outro Momento'
		END AS momento_do_acidente,
		*
	from tratamento_datas
),
cruzamentos as (
	select a.*,
	    b.aircraft_type_title,
		b.aircraft_manufacturer_title as empresa_aeronave,
		b.aircraft_model as modelo_aeronave,
		b.seats_count as qtd_assentos,
		manufacture_year as ano_aeronave
	from tratamento_strings as a
		left join mydatabase.dados_in_the_house_cenipa_depara as b on a.occurrence_code = b.occurrence_code
),
calculo_datas as (

select 
date_diff('month', data_ocorrencia, data_publicacao_report) as meses_ate_relatorio_final_cenipa, 
(year(data_ocorrencia)-try_cast(ano_aeronave as int)) as anos_operacao_ate_acidente,
* 
from cruzamentos

)
select 
year(data_ocorrencia) as ano_acidente,
substring(cast(data_ocorrencia as varchar),1,7) as ano_mes_acidente,
hora_ocorrencia as hora_ocorrencia,
classificacao_acidente,
case when fator_determinante='' or fator_determinante like '%***%' then 'Sem Identificação' else fator_determinante end as fator_determinante,
momento_do_acidente,
case when aircraft_type_title like '%***%' then 'Sem Identificação' else aircraft_type_title end as tipo_aeronave,
empresa_aeronave,
modelo_aeronave,
count(distinct occurrence_code) as qtd_acidentes,
sum(try_cast(total_fatalities as int)) as total_pessoas_falecidas,
sum(try_cast(qtd_assentos as int)) as total_assentos

from calculo_datas
group by 1,2,3,4,5,6,7,8,9

