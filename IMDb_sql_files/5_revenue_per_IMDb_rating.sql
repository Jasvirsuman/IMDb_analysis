-- Find revenue per rating and reletive performance

with genre_metrics as (
    select
        genre,
        count(*) as movies,
        round(avg(avg_rating)::numeric, 1) as avg_rating,
        round((avg(worldwide) / avg(avg_rating))::numeric, 1) as revenue_per_rating
    from "IMDb".english_comedies
    where domestic is not null
      and worldwide is not null
      and 'US' = any(string_to_array(region, ','))
    group by genre
    having count(*) >= 10
)
select
    g.*,
    round((g.revenue_per_rating / overall.avg_rpr)::numeric, 2) as relative_performance,
    ntile(4) over (order by g.revenue_per_rating desc) as quartile
from genre_metrics g
cross join lateral (
    select avg(revenue_per_rating) as avg_rpr
    from genre_metrics
) overall
order by g.revenue_per_rating desc;