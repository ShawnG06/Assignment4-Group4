class StockSearchQuery < ApplicationQuery
  def search(search: "", sector: "", exchange: "")
    sql = <<~SQL
      SELECT
        s.tickersymbol,
        c.companyname,
        c.sector,
        s.exchange,
        p.closingprice AS latest_price,
        p.tradingdate AS price_date
      FROM stocks AS s
      JOIN company AS c
        ON c.companyid = s.companyid
      LEFT JOIN LATERAL (
        SELECT closingprice, tradingdate
        FROM stockprices
        WHERE tickersymbol = s.tickersymbol
        ORDER BY tradingdate DESC
        LIMIT 1
      ) AS p ON TRUE
      WHERE (
        s.tickersymbol ILIKE $1
        OR c.companyname ILIKE $1
      )
        AND ($2 = '' OR c.sector = $2)
        AND ($3 = '' OR s.exchange = $3)
      ORDER BY s.tickersymbol
      LIMIT 100;
    SQL

    select_all(
      sql,
      [
        bind(:search, search_pattern(search)),
        bind(:sector, sector.to_s),
        bind(:exchange, exchange.to_s.upcase)
      ]
    )
  end

  def find(ticker:)
    sql = <<~SQL
      SELECT
        s.tickersymbol,
        s.exchange,
        c.companyid,
        c.companyname,
        c.sector
      FROM stocks AS s
      JOIN company AS c
        ON c.companyid = s.companyid
      WHERE s.tickersymbol = $1;
    SQL

    select_one(
      sql,
      [bind(:ticker, ticker.to_s.strip.upcase)]
    )
  end

  def price_history(ticker:, days: 30)
    days = Integer(days)

    unless days.between?(1, 365)
      raise ArgumentError, "Days must be between 1 and 365"
    end

    sql = <<~SQL
      SELECT
        tradingdate,
        openingprice,
        closingprice,
        dailymax,
        dailymin
      FROM stockprices
      WHERE tickersymbol = $1
      ORDER BY tradingdate DESC
      LIMIT $2;
    SQL

    select_all(
      sql,
      [
        bind(:ticker, ticker.to_s.strip.upcase),
        bind(:days, days, :integer)
      ]
    )
  end

  def latest_price(ticker:)
    sql = <<~SQL
      SELECT closingprice, tradingdate
      FROM stockprices
      WHERE tickersymbol = $1
      ORDER BY tradingdate DESC
      LIMIT 1;
    SQL

    select_one(
      sql,
      [bind(:ticker, ticker.to_s.strip.upcase)]
    )
  end

  def sectors
    sql = <<~SQL
      SELECT DISTINCT sector
      FROM company
      ORDER BY sector;
    SQL

    select_all(sql).map { |row| row["sector"] }
  end

  def exchanges
    sql = <<~SQL
      SELECT DISTINCT exchange
      FROM stocks
      ORDER BY exchange;
    SQL

    select_all(sql).map { |row| row["exchange"] }
  end
end
