# 🏏 IPL Teams — SQL Case Study

![SQL Server](https://img.shields.io/badge/SQL-Microsoft%20SQL%20Server-CC2927?logo=microsoftsqlserver&logoColor=white)
![Project](https://img.shields.io/badge/Project-Data%20Exploration-blue)
![Focus](https://img.shields.io/badge/Focus-Player%20Auction%20Analysis-green)

## 📌 Project Overview

This project explores **Indian Premier League (IPL) player auction prices** using **T-SQL (Microsoft SQL Server)**. Through ten analytical questions, it examines how teams allocate spending across players, which players command the highest prices, and how auction prices differ by role and player origin.

The case study demonstrates practical SQL techniques for turning player-level data into interpretable insights about **team spending and squad investment**. It analyzes auction prices rather than on-field performance or financial profitability.

## 🎯 Objectives

- Compare total player spending across IPL teams.
- Identify and rank the highest-priced players within teams and roles.
- Measure each player's share of their team's total spending.
- Segment players into price brackets.
- Compare average prices for Indian and overseas players.
- Identify players priced at or above their team's average.

## 🗂️ Repository Structure

```text
SQL_Case_study_IPL_TEAMS/
├── IPL_InsertData.sql       # Dataset setup / player data insertion
├── Data_exploration.sql     # Ten analytical SQL questions
└── README.md                # Project documentation
```

## 🛠️ Tools & SQL Techniques

**Environment:** Microsoft SQL Server / SQL Server Management Studio (SSMS)

**Techniques practiced:**

- `SELECT`, `WHERE`, `ORDER BY`, `GROUP BY`
- Aggregate functions: `SUM()`, `AVG()`, `MAX()`, `COUNT()`
- Common Table Expressions (CTEs)
- Window functions: `ROW_NUMBER()`, `OVER()`, `PARTITION BY`
- Correlated subqueries
- `CASE WHEN` for price segmentation
- Conditional aggregation
- `JOIN`, `UNION ALL`, `CAST()`

## 📊 Dataset

The analysis uses the **`IPLPlayers`** table. The SQL queries reference these fields:

| Column | Description |
|---|---|
| `Player` | Player name |
| `Team` | IPL team |
| `Role` | Player's cricket role |
| `Price_in_cr` | Player price in crore Indian rupees (INR) |
| `Type` | Player origin/category, such as Indian or overseas |

**Unit note:** 1 crore INR = 10 million INR. Prices represent values in the supplied dataset; they should not be interpreted as current auction prices without checking the dataset's season.

## 🔍 Analytical Questions

The [`Data_exploration.sql`](Data_exploration.sql) script addresses the following questions:

| # | Business question | Main SQL concepts |
|---|---|---|
| Q1 | What is the total player spending for each team? | `SUM`, `GROUP BY` |
| Q2 | Who are the three highest-priced all-rounders? | `TOP`, `WHERE`, `ORDER BY` |
| Q3 | Who is the highest-priced player in each team? | CTE, `MAX`, `JOIN` |
| Q4 | Who are the top two highest-priced players per team? | `ROW_NUMBER`, `PARTITION BY` |
| Q5 | Who are the first- and second-highest-priced players per team? | CTE, conditional aggregation |
| Q6 | What percentage of team spending does each player represent? | Windowed `SUM`, `CAST` |
| Q7 | How many players fall into high-, medium-, and low-price groups? | `CASE`, CTE, `COUNT` |
| Q8 | How do average prices compare between Indian and overseas players? | Subqueries, `AVG`, `UNION ALL` |
| Q9 | Which players cost at least their team's average player price? | Correlated subqueries |
| Q10 | Who is the highest-priced player for each role? | Correlated subquery, `MAX` |

## 💻 Example SQL Queries

### 1. Total spending by team

```sql
SELECT
    Team,
    SUM(Price_in_cr) AS TotalSpendingCr
FROM IPLPlayers
GROUP BY Team
ORDER BY TotalSpendingCr DESC;
```

**Purpose:** Compare how much each team invested in the players represented in the dataset.

### 2. Top two highest-priced players in each team

```sql
WITH RankedPlayers AS (
    SELECT
        Player,
        Team,
        Price_in_cr,
        ROW_NUMBER() OVER (
            PARTITION BY Team
            ORDER BY Price_in_cr DESC, Player
        ) AS PlayerRank
    FROM IPLPlayers
)
SELECT Player, Team, Price_in_cr, PlayerRank
FROM RankedPlayers
WHERE PlayerRank <= 2
ORDER BY Team, PlayerRank;
```

**Purpose:** Identify each team's highest-priced players. The player name provides a consistent tie-breaker when prices are equal.

### 3. Players priced above their team's average

```sql
SELECT
    p.Player,
    p.Team,
    p.Price_in_cr,
    (
        SELECT AVG(p2.Price_in_cr)
        FROM IPLPlayers AS p2
        WHERE p2.Team = p.Team
    ) AS AvgPriceByTeam
FROM IPLPlayers AS p
WHERE p.Price_in_cr > (
    SELECT AVG(p2.Price_in_cr)
    FROM IPLPlayers AS p2
    WHERE p2.Team = p.Team
)
ORDER BY p.Team, p.Price_in_cr DESC;
```

**Purpose:** Highlight players whose prices exceed their own team's average. The repository's Q9 currently uses `>=`, which also includes players exactly equal to the average.

## 💡 What This Project Demonstrates

This project showcases the ability to:

- Translate analytical questions into SQL queries.
- Perform comparative analysis across groups.
- Apply window functions for within-team rankings and spending shares.
- Use subqueries and CTEs to structure more complex analyses.
- Communicate data-analysis logic in a reproducible SQL case study.


## 👤 Author

**Jean-Martial Gahoussou**  
GitHub: [@JWulfran](https://github.com/JWulfran)

[![Built with Data Prodigy](https://img.shields.io/badge/Built_with_dataprodigy1-F5B301?style=for-the-badge)](https://github.com/dataprodigy1/SQLCaseStudy_IPL)

---

⭐ If you find this case study useful, consider starring the [repository](https://github.com/JWulfran/SQL_Case_study_IPL_TEAMS).
