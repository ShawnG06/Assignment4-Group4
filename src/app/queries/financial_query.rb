class FinancialQuery < ApplicationQuery
  def sector_comparison(
    fiscal_year:,
    min_companies: 1,
    currency: "USD"
  )
    year = Integer(fiscal_year)
    minimum = Integer(min_companies)
    currency = currency.to_s.upcase

    unless year.between?(1900, Date.current.year)
      raise ArgumentError, "Invalid fiscal year"
    end

    unless minimum.positive?
      raise ArgumentError, "Minimum companies must be positive"
    end

    unless currency.match?(/\A[A-Z]{3}\z/)
      raise ArgumentError, "Invalid currency"
    end

    sql = <<~SQL
      SELECT
        c.sector,
        COUNT(DISTINCT c.companyid) AS company_count,
        SUM(r.totalrevenue) AS total_revenue,
        ROUND(AVG(r.totalrevenue), 2) AS average_revenue,
        MAX(r.totalrevenue) AS highest_revenue,
        MIN(r.totalrevenue) AS lowest_revenue
      FROM company AS c
      JOIN annualrevenuereport AS r
        ON r.companyid = c.companyid
      WHERE r.fiscalyear = $1
        AND r.currency = $2
      GROUP BY c.sector
      HAVING COUNT(DISTINCT c.companyid) >= $3
      ORDER BY total_revenue DESC;
    SQL

    select_all(
      sql,
      [
        bind(:year, year, :integer),
        bind(:currency, currency),
        bind(:minimum, minimum, :integer)
      ]
    )
  end

  def company_growth(company_id:, currency: "USD")
    currency = currency.to_s.upcase

    unless currency.match?(/\A[A-Z]{3}\z/)
      raise ArgumentError, "Invalid currency"
    end

    sql = <<~SQL
      WITH revenue_history AS (
        SELECT
          r.fiscalyear,
          r.totalrevenue,
          r.currency,
          LAG(r.totalrevenue) OVER (
            ORDER BY r.fiscalyear
          ) AS previous_revenue,
          LAG(r.fiscalyear) OVER (
            ORDER BY r.fiscalyear
          ) AS previous_year
        FROM annualrevenuereport AS r
        WHERE r.companyid = $1
          AND r.currency = $2
      )
      SELECT
        fiscalyear,
        totalrevenue,
        currency,
        previous_revenue,
        CASE
          WHEN previous_year = fiscalyear - 1
          THEN ROUND(
            100.0 * (totalrevenue - previous_revenue)
              / NULLIF(previous_revenue, 0),
            2
          )
          ELSE NULL
        END AS growth_percentage
      FROM revenue_history
      ORDER BY fiscalyear DESC;
    SQL

    select_all(
      sql,
      [
        bind(:company_id, Integer(company_id), :integer),
        bind(:currency, currency)
      ]
    )
  end

  def fiscal_years
    sql = <<~SQL
      SELECT DISTINCT fiscalyear
      FROM annualrevenuereport
      ORDER BY fiscalyear DESC;
    SQL

    select_all(sql).map { |row| row["fiscalyear"] }
  end

  def companies
    sql = <<~SQL
      SELECT companyid, companyname, sector
      FROM company
      ORDER BY companyname
      LIMIT 200;
    SQL

    select_all(sql)
  end
end
