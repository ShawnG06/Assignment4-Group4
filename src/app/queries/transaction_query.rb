class TransactionQuery < ApplicationQuery
  def history(email:, ticker: "", type: "")
    transaction_type = type.to_s.upcase
    unless ["", "BUY", "SELL"].include?(transaction_type)
      raise ArgumentError, "Type must be BUY, SELL, or blank"
    end

    sql = <<~SQL
      SELECT
        t.id,
        t.email,
        t.tickersymbol,
        c.companyname,
        t.transactiontype,
        t.quantity,
        t.price,
        t.createdat,
        ROUND(t.quantity * t.price, 2) AS transaction_value
      FROM transactions AS t
      JOIN stocks AS s
        ON s.tickersymbol = t.tickersymbol
      JOIN company AS c
        ON c.companyid = s.companyid
      WHERE t.email = $1
        AND (
          $2 = ''
          OR t.tickersymbol = $2
        )
        AND (
          $3 = ''
          OR t.transactiontype = $3
        )
      ORDER BY t.createdat DESC, t.id DESC
      LIMIT 100;
    SQL

    select_all(
      sql,
      [
        bind(:email, email.to_s.strip.downcase),
        bind(:ticker, ticker.to_s.strip.upcase),
        bind(:type, transaction_type)
      ]
    )
  end
end
