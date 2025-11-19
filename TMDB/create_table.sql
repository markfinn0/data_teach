DROP TABLE mydatabase.dados_in_the_house_tmdb
https://www.kaggle.com/datasets/tmdb/tmdb-movie-metadata?select=tmdb_5000_movies.csv
CREATE EXTERNAL TABLE IF NOT EXISTS mydatabase.dados_in_the_house_tmdb(
budget                STRING,
genres                STRING,
homepage              STRING,
id                    STRING,
keywords              STRING,
original_language     STRING,
original_title        STRING,
overview              STRING,
popularity            STRING,
production_companies  STRING,
production_countries  STRING,
release_date          STRING,
revenue               STRING,
runtime               STRING,
spoken_languages      STRING,
status                STRING,
tagline               STRING,
title                 STRING,
vote_average          STRING,
vote_count            STRING
)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.OpenCSVSerde'
WITH SERDEPROPERTIES (
    "separatorChar" = ",",
    "quoteChar"     = "\"",
    "escapeChar"    = "\\"
)
STORED AS TEXTFILE
LOCATION 's3://dados-in-the-house/dados-in-the-house-tmdb/'
TBLPROPERTIES ('skip.header.line.count'='1');