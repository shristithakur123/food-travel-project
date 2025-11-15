-- 1️⃣ Pizza prices from last year's dataset
--    This uses your Domino's outlet + last year's price dataset
WITH pizza_data AS (
    SELECT 
        p.price_date,
        p.price
    FROM pizza_prices p
    JOIN dominos_outlets d 
        ON p.outlet_id = d.outlet_id
    WHERE d.outlet_name = 'Dominos - Indiranagar'
      AND p.price_date BETWEEN '2024-01-01' AND '2024-12-31'
),

-- 2️⃣ Select top 10 cheapest pizza days
top10_pizza_days AS (
    SELECT 
        price_date,
        price
    FROM pizza_data
    ORDER BY price ASC
    LIMIT 10
),

-- 3️⃣ Ride prices (from open datasets) at EXACT 5:30 PM 
--    Apps: Rapido, Uber, Ola, Namma Yatri
ride_data AS (
    SELECT
        r.ride_date,
        r.app_name,
        r.price AS ride_price
    FROM ride_prices r
    JOIN top10_pizza_days t
        ON r.ride_date = t.price_date
    WHERE r.ride_time = '17:30:00'
),

-- 4️⃣ For each of the 10 days, find the cheapest ride app
cheapest_app_each_day AS (
    SELECT 
        r1.ride_date,
        r1.app_name,
        r1.ride_price
    FROM ride_data r1
    WHERE r1.ride_price = (
        SELECT MIN(r2.ride_price)
        FROM ride_data r2
        WHERE r2.ride_date = r1.ride_date
    )
)

-- 5️⃣ Final output combining both pizza + ride in one clean table
SELECT
    t.price_date AS pizza_day,
    t.price AS pizza_price,
    c.app_name AS cheapest_ride_app,
    c.ride_price AS ride_price_at_530
FROM top10_pizza_days t
LEFT JOIN cheapest_app_each_day c
    ON t.price_date = c.ride_date
ORDER BY t.price ASC;
