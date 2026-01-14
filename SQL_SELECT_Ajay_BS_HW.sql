/* PART 1 – TASK 1
Task condition:
Show all animation movies released between 2017 and 2019 with rental rate more than 1, sorted alphabetically.
Business logic interpretation:
The marketing team wants to promote family-friendly animation movies from recent years that have a reasonable rental rate. I interpreted this as selecting all animation films released between 2017 and 2019, with a rental rate above 1, and sorting them alphabetically by title.
*/

-- JOIN solution
SELECT
    f.title,
    f.release_year,
    f.rental_rate
FROM public.film AS f
INNER JOIN public.film_category AS fc ON f.film_id = fc.film_id
INNER JOIN public.category AS c ON fc.category_id = c.category_id
WHERE c.name = 'Animation'
  AND f.release_year BETWEEN 2017 AND 2019
  AND f.rental_rate > 1
ORDER BY f.title ASC;

-- Subquery solution
SELECT
    f.title,
    f.release_year,
    f.rental_rate
FROM public.film AS f
WHERE f.film_id IN (
    SELECT fc.film_id
    FROM public.film_category AS fc
    INNER JOIN public.category AS c ON fc.category_id = c.category_id
    WHERE c.name = 'Animation'
)
AND f.release_year BETWEEN 2017 AND 2019
AND f.rental_rate > 1
ORDER BY f.title ASC;

-- CTE solution
WITH animation_movies AS (
    SELECT
        f.film_id,
        f.title,
        f.release_year,
        f.rental_rate
    FROM public.film AS f
    INNER JOIN public.film_category AS fc ON f.film_id = fc.film_id
    INNER JOIN public.category AS c ON fc.category_id = c.category_id
    WHERE c.name = 'Animation'
)
SELECT
    title,
    release_year,
    rental_rate
FROM animation_movies
WHERE release_year BETWEEN 2017 AND 2019
  AND rental_rate > 1
ORDER BY title ASC;

-- Advantages and Disadvantages:
-- JOIN: Clear relationships, efficient for this use case, easy to maintain. Slightly more verbose.
-- Subquery: Keeps main query simple, but can be less efficient and harder to debug for complex logic.
-- CTE: Improves readability and maintainability, especially for complex logic. May use more memory for simple queries.

/* PART 1 – TASK 2
Task condition:
Calculate revenue earned by each store after March 2017 (from April onwards). Address and address2 should be shown as a single column.
Business logic interpretation:
The finance department wants to assess store profitability after Q1 2017 using actual payment dates. I interpreted this as summing all payments from April 2017 onwards, grouped by store address (combining address and address2).
*/

-- JOIN solution
SELECT
    CONCAT(a.address, ' ', COALESCE(a.address2, '')) AS full_address,
    SUM(p.amount) AS revenue
FROM public.payment AS p
INNER JOIN public.staff AS s ON p.staff_id = s.staff_id
INNER JOIN public.store AS st ON s.store_id = st.store_id
INNER JOIN public.address AS a ON st.address_id = a.address_id
WHERE p.payment_date >= DATE '2017-04-01'
GROUP BY a.address, a.address2
ORDER BY revenue DESC;

-- Subquery solution
SELECT
    full_address,
    SUM(amount) AS revenue
FROM (
    SELECT
        CONCAT(a.address, ' ', COALESCE(a.address2, '')) AS full_address,
        p.amount
    FROM public.payment AS p
    INNER JOIN public.staff AS s ON p.staff_id = s.staff_id
    INNER JOIN public.store AS st ON s.store_id = st.store_id
    INNER JOIN public.address AS a ON st.address_id = a.address_id
    WHERE p.payment_date >= DATE '2017-04-01'
) AS payments
GROUP BY full_address;

-- CTE solution
WITH store_payments AS (
    SELECT
        CONCAT(a.address, ' ', COALESCE(a.address2, '')) AS full_address,
        p.amount
    FROM public.payment AS p
    INNER JOIN public.staff AS s ON p.staff_id = s.staff_id
    INNER JOIN public.store AS st ON s.store_id = st.store_id
    INNER JOIN public.address AS a ON st.address_id = a.address_id
    WHERE p.payment_date >= DATE '2017-04-01'
)
SELECT
    full_address,
    SUM(amount) AS revenue
FROM store_payments
GROUP BY full_address;

-- Advantages and Disadvantages:
-- JOIN: Efficient and clear, but can be verbose for complex aggregations.
-- Subquery: Separates logic, which can help readability, but structure is more complex.
-- CTE: Most readable and maintainable, especially for multi-step logic. Slight overhead for simple aggregations.

/* PART 1 – TASK 3
Task condition:
Show top 5 actors by number of movies released after 2015.
Business logic interpretation:
The marketing department wants to identify actors with high recent activity. I interpreted this as counting movies per actor released after 2015 and returning the top 5.
*/

-- JOIN solution
SELECT
    a.first_name,
    a.last_name,
    COUNT(fa.film_id) AS number_of_movies
FROM public.actor AS a
INNER JOIN public.film_actor AS fa ON a.actor_id = fa.actor_id
INNER JOIN public.film AS f ON fa.film_id = f.film_id
WHERE f.release_year > 2015
GROUP BY a.first_name, a.last_name
ORDER BY number_of_movies DESC
LIMIT 5;

-- Subquery solution
SELECT
    first_name,
    last_name,
    number_of_movies
FROM (
    SELECT
        a.first_name,
        a.last_name,
        COUNT(fa.film_id) AS number_of_movies
    FROM public.actor AS a
    INNER JOIN public.film_actor AS fa ON a.actor_id = fa.actor_id
    INNER JOIN public.film AS f ON fa.film_id = f.film_id
    WHERE f.release_year > 2015
    GROUP BY a.first_name, a.last_name
) AS actor_stats
ORDER BY number_of_movies DESC
LIMIT 5;

-- CTE solution
WITH actor_movies AS (
    SELECT
        a.first_name,
        a.last_name,
        COUNT(fa.film_id) AS number_of_movies
    FROM public.actor AS a
    INNER JOIN public.film_actor AS fa ON a.actor_id = fa.actor_id
    INNER JOIN public.film AS f ON fa.film_id = f.film_id
    WHERE f.release_year > 2015
    GROUP BY a.first_name, a.last_name
)
SELECT *
FROM actor_movies
ORDER BY number_of_movies DESC
LIMIT 5;

-- Advantages and Disadvantages:
-- JOIN: Efficient, clear, and easy to follow. Can become verbose with more complex requirements.
-- Subquery: Keeps main query focused, can be easier to test. Slightly less readable for beginners.
-- CTE: Most maintainable and clear, especially for multi-step logic. Slightly more overhead for simple queries.

/* PART 1 – TASK 4
Task condition:
Show number of Drama, Travel, and Documentary movies per year.
Business logic interpretation:
The marketing team wants to understand yearly genre production trends to plan genre-specific campaigns. I interpreted this as counting the number of movies in each of these genres per year, handling NULLs where necessary.
*/

-- JOIN solution
SELECT
    f.release_year,
    SUM(CASE WHEN c.name = 'Drama' THEN 1 ELSE 0 END) AS number_of_drama_movies,
    SUM(CASE WHEN c.name = 'Travel' THEN 1 ELSE 0 END) AS number_of_travel_movies,
    SUM(CASE WHEN c.name = 'Documentary' THEN 1 ELSE 0 END) AS number_of_documentary_movies
FROM public.film AS f
LEFT JOIN public.film_category AS fc ON f.film_id = fc.film_id
LEFT JOIN public.category AS c ON fc.category_id = c.category_id
GROUP BY f.release_year
ORDER BY f.release_year DESC;

-- Subquery solution
SELECT
    release_year,
    SUM(drama_flag) AS number_of_drama_movies,
    SUM(travel_flag) AS number_of_travel_movies,
    SUM(doc_flag) AS number_of_documentary_movies
FROM (
    SELECT
        f.release_year,
        CASE WHEN c.name = 'Drama' THEN 1 ELSE 0 END AS drama_flag,
        CASE WHEN c.name = 'Travel' THEN 1 ELSE 0 END AS travel_flag,
        CASE WHEN c.name = 'Documentary' THEN 1 ELSE 0 END AS doc_flag
    FROM public.film AS f
    LEFT JOIN public.film_category AS fc ON f.film_id = fc.film_id
    LEFT JOIN public.category AS c ON fc.category_id = c.category_id
) AS genre_data
GROUP BY release_year
ORDER BY release_year DESC;

-- CTE solution
WITH yearly_genres AS (
    SELECT
        f.release_year,
        CASE WHEN c.name = 'Drama' THEN 1 ELSE 0 END AS drama_flag,
        CASE WHEN c.name = 'Travel' THEN 1 ELSE 0 END AS travel_flag,
        CASE WHEN c.name = 'Documentary' THEN 1 ELSE 0 END AS doc_flag
    FROM public.film AS f
    LEFT JOIN public.film_category AS fc ON f.film_id = fc.film_id
    LEFT JOIN public.category AS c ON fc.category_id = c.category_id
)
SELECT
    release_year,
    SUM(drama_flag) AS number_of_drama_movies,
    SUM(travel_flag) AS number_of_travel_movies,
    SUM(doc_flag) AS number_of_documentary_movies
FROM yearly_genres
GROUP BY release_year
ORDER BY release_year DESC;

-- Advantages and Disadvantages:
-- JOIN: Accurate aggregation, handles NULLs well. Slightly more complex CASE logic.
-- Subquery: Logic is separated, which can help clarity. More verbose, can be less efficient.
-- CTE: Most readable and maintainable, especially for multi-step logic. Slight overhead for simple aggregations.

/* PART 2 – TASK 1
Task condition:
Show three employees who generated the most revenue in 2017.
Business logic interpretation:
HR wants to reward staff based on payment processing in 2017. I interpreted this as summing payments per staff for 2017 and returning the top three, showing the last store they worked in.
*/

SELECT
    s.staff_id,
    s.first_name,
    s.last_name,
    s.store_id,
    SUM(p.amount) AS total_revenue
FROM public.payment AS p
INNER JOIN public.staff AS s ON p.staff_id = s.staff_id
WHERE p.payment_date BETWEEN DATE '2017-01-01' AND DATE '2017-12-31'
GROUP BY s.staff_id, s.first_name, s.last_name, s.store_id
ORDER BY total_revenue DESC
LIMIT 3;

-- Advantages: Simple and efficient aggregation, clearly shows which staff contributed most to revenue.
-- Disadvantages: Shows only the store_id from the staff table, not tracking store changes within the year.

/* PART 2 – TASK 2
Task condition:
Show 5 most rented movies and expected audience age group.
Business logic interpretation:
Management wants to know which movies are most popular and their target audience. I interpreted this as counting rentals per movie and mapping the MPAA rating to an age group.
*/

SELECT
    f.title,
    COUNT(r.rental_id) AS number_of_rentals,
    CASE
        WHEN f.rating = 'G' THEN 'All ages'
        WHEN f.rating = 'PG' THEN '8+'
        WHEN f.rating = 'PG-13' THEN '13+'
        WHEN f.rating = 'R' THEN '17+'
        ELSE '18+'
    END AS expected_age_group
FROM public.film AS f
INNER JOIN public.inventory AS i ON f.film_id = i.film_id
INNER JOIN public.rental AS r ON i.inventory_id = r.inventory_id
GROUP BY f.title, f.rating
ORDER BY number_of_rentals DESC
LIMIT 5;

-- Advantages: Directly links rentals to films and provides a clear mapping to age groups. Easy to adjust age group logic.
-- Disadvantages: Assumes all ratings are mapped correctly; any new ratings would need to be added.

/* PART 3 – V1
Task condition:
Find actors with the longest inactivity period.
Business logic interpretation:
The marketing team wants to highlight actors with notable career breaks. I interpreted this as calculating the gap between the current year and the last release year for each actor.
*/

SELECT
    a.first_name,
    a.last_name,
    EXTRACT(YEAR FROM CURRENT_DATE) - MAX(f.release_year) AS inactivity_years
FROM public.actor AS a
INNER JOIN public.film_actor AS fa ON a.actor_id = fa.actor_id
INNER JOIN public.film AS f ON fa.film_id = f.film_id
GROUP BY a.first_name, a.last_name
ORDER BY inactivity_years DESC;

-- Advantages: Simple and effective for identifying actors with the longest break since their last film.
-- Disadvantages: Does not show gaps between films, only the time since the last film.

/* PART 3 – V2
Task condition:
Identify gaps between sequential films per actor.
Business logic interpretation:
The marketing team wants to analyze actors' inactivity periods between films. I interpreted this as finding the largest gap in release years between any two films for each actor.
*/

WITH actor_films AS (
    SELECT
        a.actor_id,
        a.first_name,
        a.last_name,
        f.release_year
    FROM public.actor AS a
    INNER JOIN public.film_actor AS fa ON a.actor_id = fa.actor_id
    INNER JOIN public.film AS f ON fa.film_id = f.film_id
)
SELECT
    af1.first_name,
    af1.last_name,
    af2.release_year - af1.release_year AS gap_years
FROM actor_films AS af1
INNER JOIN actor_films AS af2
    ON af1.actor_id = af2.actor_id
   AND af2.release_year > af1.release_year
ORDER BY gap_years DESC;

-- Advantages: Identifies the largest gaps between any two films for each actor, useful for finding notable career breaks.
-- Disadvantages: May produce multiple rows per actor; further aggregation may be needed to find the maximum gap per actor.