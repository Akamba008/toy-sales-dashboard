# Toy Sales Dashboard

An interactive Power BI dashboard that explores sales at a fictional chain of 50 toy stores in Mexico: what sells, what makes money, where, and when. The findings are also reproduced in SQL.

![Overview page](images/overview.png)

## Main findings

**1. The product with the most revenue isn't the most profitable.**
Lego Bricks brings in the most revenue (about $2.4M) but ranks third for profit (about $0.3M), because the margin on each sale is small. Colorbuds is first for both units sold and profit (about $0.83M).

**2. Airport stores sell the most per store.**
Airports have the lowest total sales, but only 3 stores. Each one sells about 32,000 units, roughly 50% more than stores in other locations. Downtown leads on total sales because it has 29 of the 50 stores.

**3. Sales spike on Children's Day.**
Sales jump on 30 April in both years: 3,307 units in 2022 and 5,095 in 2023. That is Día del Niño, Children's Day in Mexico. I would recommend building up stock before that date.

![Children's Day page](images/childrens-day.png)

## Checking a finding

Magic Sand sold 998 units on 30 April 2023, about 1 in 5 of all units sold that day. At first I calculated that this was 15 times its daily average.

When I compared it with the year before, Magic Sand had no sales at all on 30 April 2022. It only launched on 29 July 2022, so my average had included months when it wasn't on sale. I corrected this, then noticed that its slow first few months were still pulling the average down. I have left the multiple out until I can compare it with a fairer period.

## Checked in SQL

I rebuilt the analysis in PostgreSQL to check the dashboard's numbers a second way. The queries are in [`analysis.sql`](analysis.sql), each with its answer as a comment, and every result matched the dashboard.

| Query | What it shows |
|---|---|
| Units, revenue and profit for each product | Colorbuds makes the most profit ($834,944). Lego Bricks has the most revenue ($2,388,883). |
| Units per store, by location | An airport store sells 32,147 units on average. The other locations are between 20,054 and 21,657. |
| The five busiest days | 30 April 2023 is first with 5,095 units. 30 April 2022 (3,307) is outside the top five: Christmas Eve 2022 was higher, with 3,586. |
| Rank of each product by units, revenue and profit | Lego Bricks is 7th for units, 1st for revenue and 3rd for profit. |

It uses joins, `GROUP BY`, `COUNT(DISTINCT ...)` and the window function `RANK() OVER (...)`.

## How I built it

**Cleaning (Power Query)**
- Removed the `$` sign from prices and costs that had loaded as text, and changed them to decimals
- Fixed a city that was spelt two ways
- Removed an extra symbol from the product IDs, which was stopping every sale from matching a product

**Data model**
- Four tables: sales, products, stores and inventory
- One-to-many relationships from products and stores to sales and inventory, with single-direction filters

**Measures (DAX)**

```dax
Total Revenue = SUMX(sales, sales[Units] * RELATED(products[Product_Price]))

Total Profit = SUMX(sales, sales[Units] * (RELATED(products[Product_Price]) - RELATED(products[Product_Cost])))
```

## Limits

- The data is fictional, so the findings describe this dataset and not a real business.
- There are only 3 airport stores, so one busy store could affect the average.
- There are only two Children's Days in the data.
- Dollar and unit totals are rounded.

## What I would look at next

- Whether the shops hold enough stock before Children's Day, using the inventory table
- Why profit from Colorbuds was lower in 2023
- Profit margin by product and by store

## Tools

Power BI Desktop, Power Query, DAX, SQL (PostgreSQL)

## Data

[Mexico Toy Sales](https://mavenanalytics.io/data-playground/mexico-toy-sales) from Maven Analytics (public domain). It covers a fictional chain called Maven Toys, from January 2022 to September 2023.
