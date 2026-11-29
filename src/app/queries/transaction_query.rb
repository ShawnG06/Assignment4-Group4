class TransactionQuery < ApplicationQuery
  def history(email:, ticker: "", type: "")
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

        ROUND (
          t.quantity * t.price, 2
        ) AS transaction_value

        FROM transactions AS t 
        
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

    select_all(sql, [bind(:email, email), bind(:ticker, ticker.to_s.upcase)]
    )

  end

end
