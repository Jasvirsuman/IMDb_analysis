-- Query to get avg budget and box office per genre group, along with profit/loss

select 
    genre,
    count(*) as movie_count,
    round(avg(budget), 1) as avg_budget,
    round(avg(worldwide), 1) as avg_worldwide_box_office,
    round((avg(worldwide) / 2) - avg(budget), 1) as profit_or_loss
from "IMDb".english_comedies
where 
	budget is not null and
    worldwide is not null
group by genre
having count(*) > 8
order by profit_or_loss desc, avg_worldwide_box_office desc, avg_budget;
