# Introduction to Project

A while back, I watched a video from Patrick cc on Youtube where he explained why Hollywood doesn't make pure comedy movies anymore. He cited two main reasons: 1) Comedy movies aren't that profitable, 2) You can't make fun of people anymore or in other words any jokes or sketches towards groups of people aren't tolerated anymore.


While both reasons sound likely in the current Entertainment market, I wanted to look deeper into the financial side of things and what the data suggests about the downfall of comedy movie productions. This analysis clearly explains, from a financial point of view, why producing pure comedy movies in 2026 don’t make sense anymore. 


# Outline of Analysis and Tools Used

The core datasets were obtained from the IMDb non-commercial datasets. Two tsv files were used: (titlebasics.tsv.gz) and (title.ratings.tsv.gz). While I tried to utilize title.akas.tsv.gz to get the original language and original country of the movies, it turned out to be useless as it has - multiple rows for language but 1st row != original language, making it impossible to know which language is original. Secondly, the region had the same issue but even worse, where each region had its own row which made it impossible to find the country of origin to filter for Hollywood movies only.


So, to get the original language of the movies and region; to filter for only Hollywood comedy movies, I used TMDB’s API instead. All the web scraping was done using Python, specifically asyncio and beautiful soup, while also utilizing Pyspark for faster manipulation.


Postgres was used to create a view and execute 5 important queries that provide understanding and insight into financial analysis of Hollywood movies. Additionally, Python’s matplotlib and seaborn were used for the visualization of these queries. 

Resources Used: 

- IMDb's Datasets Link: https://developer.imdb.com/non-commercial-datasets/

- Python Code Files: [IMDb_python_files](IMDb_python_files)

- SQL Files: [IMDb_sql_files](/IMDb_sql_files/)

- 3 Main Datasets Used: [IMDb_csv_files](/IMDb_csv_files/)

# Analysis and Visualizations

To even start with the analysis I needed the relevant data. While IMDb had one useful dataset (Titles Basic), the second dataset was completely created using web scraping from two sites (Box office mojo & TMDB). The third dataset was also available on IMDb’s website which was filtered (not cleaned) using entirely postgres. I have questions that would give me clarification into if Hollywood movies are profitable or not also if the claims of Patric cc are valid. 


### Q1. What are the trends of top grossing Hollywood comedy movies?

```sql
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
```

Here [english_comedies](/IMDb_sql_files/0_view_comedy_movies.sql) is [a View](/IMDb_sql_files/0_view_comedy_movies.sql) that I have created to filter the 3 tables to show only pure Hollywood comedy movies. 

#### The query shows top 10 highest grossing comedy movies. 

| tconst    | title                    | release_year | genre                 | budget     | worldwide   |
|-----------|--------------------------|--------------|-----------------------|------------|-------------|
| tt1411697 | The Hangover Part II     | 2011         | Comedy                | 80000000   | 586764305   |
| tt33612209| The Devil Wears Prada 2  | 2026         | Comedy,Drama          |            | 557025726   |
| tt1637725 | Ted                      | 2012         | Comedy                | 50000000   | 549368315   |
| tt0290002 | Meet the Fockers         | 2004         | Comedy,Romance        | 80000000   | 522657936   |
| tt0315327 | Bruce Almighty           | 2003         | Comedy,Fantasy        | 81000000   | 484592874   |
| tt0099785 | Home Alone               | 1990         | Comedy,Family         | 18000000   | 477383642   |
| tt1119646 | The Hangover             | 2009         | Comedy                | 35000000   | 469329319   |
| tt0100405 | Pretty Woman             | 1990         | Comedy,Romance        | 14000000   | 463406268   |
| tt2049403 | Beetlejuice Beetlejuice  | 2024         | Comedy,Fantasy,Horror |            | 452000435   |
| tt0107614 | Mrs. Doubtfire           | 1993         | Comedy,Drama,Family   | 25000000   | 441286195   |

- It is clear from [the results](/IMDb_python_files/3_visualize_all_sql_queries.ipynb) that the highest grossing movies tend to produce sequels. 8 out of 10 movies have or are sequels of a movie. This means that if you manage to produce a successful comedy movie, it will almost surely lead to a franchise. So the potential of earnings is really high given you can produce a high grossing movie.

- In recent years, only sequels have managed to produce high box office numbers in recent years. And if I’m being nitpicky, Devil Wears Prada 2 isn’t even a comedy focused movie. Regardless, this just goes to show that Hollywood is in its everything nostalgia era and it is a profitable market indeed. 

### Q2. What are the year-over-year trends for the overall industry revenue?

```sql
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
```

#### This query groups comedy movies by year, aggregates it using average & median, and calculates you change using LAG. 


![yoy_trends](/charts_IMDb/1_yoy_revenue_trends.png)
*Grouped bar chart showing median and average revenue per year, with lines for the yoy change*

- Right off the bat, we see there is a significant difference between median and average revenue. While avg revenue might be inflated by a few high performing comedy movies, the median gives a better and realistic understanding of the picture when considering the scale of comedy productions each year. 

- From the chart it is clear that there is extreme volatility in revenue for both median and avg box office, so there is no reliable earning guarantee, which in turn makes comedy producers hesitant to greenlit new movies. 

### Q3. What is the earning potential or profitability of comedy movies?

```sql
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
```

#### This query shows the average budget and box office for each group of diffrent genres, along with the total profit/loss with 50-50 revenue share. 

>⚠️**Note:** I calculated average profit/loss using a generous 50-50 profit share, where 50% total box office goes to cinemas

![profitability](/charts_IMDb/2_profitability.png)
*Bar chart showing profit/loss with a 50-50 revenue share, along with average budget (left) and average box office (right)*

- At best the production/distribution companies can expect around **22 Million** dollars in profit on average. While a few movies might make more, from an overall industry perspective, it is not a highly attractive investment when considering **at least a 22.5 Million budget** is required to make the movies in the first place, excluding marketing costs. 

- Even though it may not be profitable to make comedy movies, but the ones that stand out to the audience, have a unique potential to make sequels, even 10 or 20 years later as seen with beetlejuice and devil wears prada 2 

### Q4. What is the earning potential in the international market and what genres rely most on this market?

>⚠️**Note:** In order to get the most accurate results for Hollywood only movies, the region attribute from TMDB was used. However, this contains array of multiple regions where movies were shot, e.g. (GB, US). As there is no way to know which country the movie belongs to. So this data has a flaw where it has movies from countries like England and Australia, where international means (US market). So there is a limitation in terms of accuracy of international market analysis that should be kept in mind.

```sql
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
```

#### This query shows the avg & median international box office per genre group, along with its volatility and dependence rate. 

- 8 out of 31 genre groups typically do not make any money in the international market. This showcases a small market and limited earning potential. 


- Biographical-comedy movies highly rely on the international market to be successful. This sub genre also has the highest volatility at around 87.7 million dollars. So biographical-comedies are overall a gamble where either a lot of money is to be made or none at all. 

![intl_stats](/charts_IMDb/3_domestic_vs_international_revenue.png)
*Chart to showcase percentage of domestic and international share per genre group*


### Q5. What does the ratings say about the overall revenue? 

While the ratings don’t directly correlate with the revenue, it does reveal an interesting pattern to understand more about the industry. 

```sql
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
```

#### This query shows the average rating, average revenue and the quartile of revenue for various genre groups. 

![pie_chart](/charts_IMDb/4_1_per_raing_revenue.png)
*Pie chart showcasing the per rating revenue of each genre group, coloured based on quartile*


![lollipop bar](/charts_IMDb/4_2_relative_performance.png)
*Lollipop chart to visualize the relative performance of each quartile*

- Family movies might not have high ratings, but these do make more money than other categories, per single IMDb rating. Family tag shows up 4 times and 3 times it is in the first top performing quartile with the average rating of ~5.5  stars. 


- This explains why the family movie subgenre has persisted even through the streaming era, because people tend to watch these movies even though they might not be the best movies for the comedy genre.  


# Conclusion

In conclusion, Patrick cc was correct that in general, comedy movies don’t make much profit which is why Hollywood isn’t producing them anymore. Here's a quick summary of insights that might be relevant for future comedy movie producers:

- The overall market is highly volatile and profit potential is really low.
- Upfront cost of production overwhelmingly reduces the chances of turning in profits. 
- Unlike other genres like action or animation, the comedy genre is limited to mostly domestic audiences.
- If you make a movie that is unanimously liked, you’ll be swimming in money from sequels/remakes even after a 10-20 year delay.
- Current market is ruled by nostalgia, comedy movies with enough popularity and/or cult-classic status have great potential of generating high revenue
- Lastly, the family-comedy subgenre may be the last remaining profitable genre, at least from streaming services revenue perspective.
