-- Simple query to get top 10 highest grossing movies
select 
	tconst, 
	title,
	release_year,
	genre, 
	budget, 
	worldwide
from "IMDb".english_comedies
where 
	worldwide is not null
order by 
	worldwide desc
limit 10;