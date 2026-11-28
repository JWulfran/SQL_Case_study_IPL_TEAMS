-- Check data
SELECT *
FROM IPLPlayers;

-- Q1 - Find the total spending on players for each team

SELECT 
    Team,
    SUM(Price_in_cr) AS "Total spending"
FROM IPLPlayers
GROUP BY Team
ORDER BY "Total spending" DESC;

-- Q2 - Find the top 3 highest-paid 'All-rounders' across teams

SELECT TOP 3 Player, Team, Price_in_cr
FROM IPLPlayers
WHERE IPLPlayers.Role = 'All-rounder'
ORDER BY Price_in_cr DESC;

-- Q3 - Find the highest-priced place in each teams
WITH CTE_MP AS (
    SELECT Team,
        MAX(Price_in_cr) as MaxPrice
    FROM IPLPlayers
    GROUP BY Team
)
SELECT i.Team, i.Player, c.MaxPrice
FROM IPLPlayers i
JOIN CTE_MP AS c
ON i.Team = c.Team
WHERE i.Price_in_cr = MaxPrice;

-- Q4 - Rank players by their price within each team and list the top 2 for every team
WITH RankWithInTeam_CTE AS (
    SELECT Player, Team, Price_in_cr,
    ROW_NUMBER() OVER(PARTITION BY Team ORDER BY Price_in_cr DESC) AS RanKWithInTeam
    FROM IPLPlayers
)
SELECT *
FROM RankWithInTeam_CTE
WHERE RanKWithInTeam <= 2;

-- Q5 - Find the most expensive player from each team, along with the second-most expensive player's name and price
WITH RankWithInTeam_CTE AS (
    SELECT Player, Team, Price_in_cr,
    ROW_NUMBER() OVER(PARTITION BY Team ORDER BY Price_in_cr DESC) AS RanKWithInTeam
    FROM IPLPlayers
)
SELECT Team,
    MAX(CASE WHEN RanKWithInTeam = 1 THEN Player END) AS MostExpensivePlayer,
    MAX(CASE WHEN RanKWithInTeam = 1 THEN Price_in_cr END) AS HighestPrice,
    MAX(CASE WHEN RanKWithInTeam = 2 THEN Player END) AS SecondMostExpensivePlayer,
    MAX(CASE WHEN RanKWithInTeam = 2 THEN Price_in_cr END) AS SecondHighestPrice
FROM RankWithInTeam_CTE
GROUP BY Team;

-- Q6 - Calculate the percentage contribution of each player's price to thier team's total spending
SELECT Team, Player, Price_in_cr,
    CAST((Price_in_cr / SUM(Price_in_cr) OVER(PARTITION BY Team)) * 100 AS DECIMAL(10,2)) AS ContrPctByPlayer
FROM IPLPlayers;

-- Q7 - Classify players as 'High', 'Medium' or 'Low' priced based on the following rules :
--      - High : Price > 15
--      - Medium : Price between 5 and 15
--      - Low : Price < 15
-- And find out the number of players in each bracket
WITH CTE_ClassPlayer AS (
    SELECT Team, Player, Price_in_cr,
        CASE
            WHEN Price_in_cr > 15 THEN 'High'
            WHEN Price_in_cr BETWEEN 5 AND 15 THEN 'Medium'
            ELSE 'Low'
        END AS PriceCategory
    FROM IPLPlayers
)
SELECT Team, PriceCategory, COUNT(*) AS NoOfPlayers
FROM CTE_ClassPlayer
GROUP BY Team, PriceCategory
ORDER BY Team, PriceCategory;

-- Q8 - Find the average price of Indians players and compare it with overseas players using a subquery
SELECT
    'Indian' AS PlayerOrigin,
    (SELECT AVG(Price_in_cr)
     FROM IPLPlayers
     WHERE [Type] LIKE 'Indian%') AS AvgPrice
UNION ALL
SELECT
    'Overseas' AS PlayerOrigin,
    (SELECT AVG(Price_in_cr)
     FROM IPLPlayers
     WHERE [Type] LIKE 'Overseas%') AS AvgPrice;

-- Q9 - Identify players who are earn more than the average price of their teams
SELECT Player, Team, Price_in_cr,
    (
        SELECT AVG(p2.Price_in_cr)
        FROM IPLPlayers p2
        WHERE p2.Team = p.Team
    ) AS AvgPriceByTeam
FROM IPLPlayers p
WHERE Price_in_cr >= (
    SELECT AVG(p2.Price_in_cr)
    FROM IPLPlayers p2
    WHERE p2.Team = p.Team 
)
ORDER BY p.Team, p.Price_in_cr;

-- Q10 - For each role, find he most expensive player and their price using a correlated subquery
SELECT Player, Team, Role, Price_in_cr
FROM IPLPlayers p
WHERE Price_in_cr = (
    SELECT MAX(Price_in_cr)
    FROM IPLPlayers
    WHERE Role = p.Role
);