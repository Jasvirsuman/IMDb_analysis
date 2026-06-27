-- CTE to get avg and median revenue per year, along with YoY change

with yearly_rev as (
	select 
		release_year,
		count (*) as total_movies,
		percentile_cont(0.5) within group (order by worldwide) as median_yearly_revenue,
		round(avg(worldwide), 1) as avg_yearly_revenue
	from "IMDb".english_comedies
	where 
	    worldwide is not null and
	    'US' = any(string_to_array(region, ','))
	group by release_year
	order by release_year)
select release_year, 
	total_movies, 
	median_yearly_revenue,
	round((100 * (median_yearly_revenue - lag(median_yearly_revenue) over(order by release_year)) /
	lag(median_yearly_revenue) over(order by release_year))::numeric, 1) as yoy_change_median,
	avg_yearly_revenue,
	round(100 * (avg_yearly_revenue - lag(avg_yearly_revenue) over (order by release_year)) /
	lag(avg_yearly_revenue) over(order by release_year), 1) as yoy_change_average
from yearly_rev;