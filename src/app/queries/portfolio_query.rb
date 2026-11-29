class PortfolioQuery < ApplicationQuery
  def holdings(email:)
    sql = <<~SQL 
      h.tickersymbol,
      c.companyname,
      c.sector,
      h.quantity,
      h.averageprice,

      p.closingprice AS latest_price,
      p.tradingdate AS price_date,

      ROUND(
        h.quantity * h.averageprice, 2
      )AS invested_value,

      ROUND(
      h.quantity * p.closingprice, 2
      ) AS market_value,

      ROUND(
        h.quantity * (p.closingprice - h.averageprice), 2
      ) AS unrealized_profit,

      ROUND(
        100.0 * (
          p.closingprice - h.averageprice
        ) /NULLF(h.averageprice, 0), 2
      ) AS return_percentage

      FROM holdings AS h

      JOIN stocks AS s
        ON s.tickersymbol = h.tickersymbol

      JOIN company AS c 
        ON c.companyid = s.companyid

      LEFT JOIN LATERAL (
        SELECT closingprice, tradingdate
        FROM stockprices
        WHERE tickersymbol = h.tickersymbol
        ORDER BY tradingdate DESC
          LIMIT 1
      ) AS p ON TRUE

      WHERE h.email = $1
        AND h.quantity > 0
      ORDER BY market_value DESC NULLS LAST;
      SQL

      select_all(
        sql,
        [bind(:email, email)]
      )
  end

  def summary(email:)
    sql = <<~SQL
      SELECT
        u.email,
        u.balance AS cash_balance,

        COUNT (h.tickersymbol) AS stock_count,

        COALESCE(
          SUM(h.quantity * h.averageprice), 0
        ) AS invested_value,

        COALESCE(
          SUM(h.quantity * p.closingprice), 0
        ) AS priced_market_value,

        COUNT(h.tickersymbol) FILTER(
          WHERE p.closingprice IS NULL
        ) AS unpriced_holdings,

        CASE 
          WHEN COUNT(h.tickersymbol) FILTER (
            WHERE p.closingprice IS NULL
          ) = 0 
          THEN u.balance + COALESCE(
            SUM(h.quantity * p.closingprice), 0
          )
          ELSE NULL
        END AS total_portfolio_value

        FROM users AS u

        LEFT JOIN holdings AS h
          ON h.email = u.email
          AND h.quantity > 0

        LEFT JOIN LATERAL (
          SELECT closingprice
          FROM stockprices
          WHERE tickersymbol = h.tickersymbol
          ORDER BY tradingdate DESC
          LIMIT 1
        ) AS p ON TRUE

        WHERE u.email = $1

        GROUP BY u.email, u.balance;
    SQL

    select_one(
      sql, [bind(:email, email)]
    )
  end
end
