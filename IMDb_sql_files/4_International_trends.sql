-- Query to analyze international market

with genre_boxoffice as (
    select
        genre,
        domestic,
        worldwide,
        worldwide - domestic as international_box
    from "IMDb".english_comedies
    where domestic is not null
      and worldwide is not null
      and worldwide >= domestic
      and 'US' = any(string_to_array(region, ','))
),
genre_stats as (
    select
        genre,
        count(*) as movies,
        round(avg(domestic), 1) as avg_domestic_box,
        round(avg(international_box), 1) as avg_international_box,
        round((percentile_cont(0.5) within group (order by international_box))::numeric, 1
        ) as median_international_box,
        round(stddev(international_box), 1) as intl_box_volatility,
        round(avg(international_box) / avg(worldwide), 2
        ) as international_share
    from genre_boxoffice
    group by genre
    having count(*) > 8
)
select
    *,
    dense_rank() over (
        order by international_share desc
    ) as international_share_rank,
    dense_rank() over (
        order by avg_international_box desc
    ) as international_box_rank
from genre_stats
order by
    international_share_rank,
    international_box_rank;