-- What is happening here? --
-- I have 3 tables. From the 1st table (comedy_movies), I have cleaned and extracted key attributes, excluding mix comedy movies like animation-comedy or adventure-comedy. For this analysis I’m only interested in Hollywood movies with comedy as the focal point, not adventure/music/animation.

-- Then I used the movie_language table to get strictly english language movies containing the US as a region, where at least 1 financial column is not null. Note: While region != original country of production, it is a close enough identifier for it. 

-- The final table using this view has a total of 3449 instances. 

create view "IMDb".english_comedies as
with view_comedy as (
	select cm.tconst as tconst,
		cm.genres as genre,
		cm."primaryTitle" as title, 
		replace(cm."startYear"::text, ',', '') as release_year,
		cm."runtimeMinutes" as runtime,
		ml.budget as budget,
		ml.domestic_box_office as domestic,
		ml.international_box_office as international,
		ml.worldwide_box_office as worldwide,
		mr."averageRating" as avg_rating,
		ml.region as region
	from "IMDb".comedy_movies cm
	inner join "IMDb".movie_language ml on cm.tconst=ml.tconst 
	inner join "IMDb".movie_ratings mr on cm.tconst=mr.tconst 
	where
		cm.genres not ilike all (array['%Adventure%', '%Animation%', '%Music%', '%Musical%']) and
		ml.original_language = 'en' and
		mr."averageRating" is not null and
		(ml.worldwide_box_office is not null or 
		ml.domestic_box_office is not null or
		ml.international_box_office is not null or 
		ml.budget is not null)
		)
select *
from view_comedy;
	
	
	
	