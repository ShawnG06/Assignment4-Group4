class AnalysisQuery < ApplicationQuery
  def search(
    recommendation: "",
    min_accuracy: "0.70",
    sector: ""
  )
    accuracy = BigDecimal(min_accuracy.to_s)

    unless accuracy.finite? && accuracy.between?(0, 1)
      raise ArgumentError, "Accuracy must be between 0 and 1"
    end

    recommendation = recommendation.to_s.upcase
    unless ["", "BUY", "SELL", "HOLD"].include?(recommendation)
      raise ArgumentError, "Invalid recommendation"
    end

    sql = <<~SQL
      SELECT
        a.analysisuuid,
        a.tickersymbol,
        c.companyname,
        c.sector,
        a.predictedprice,
        a.recommendation,
        a.modelaccuracy,
        a.predictiontimestamp,
        a.reasoning,
        p.closingprice AS latest_price,
        ROUND(
          100.0 * (a.predictedprice - p.closingprice)
            / NULLIF(p.closingprice, 0),
          2
        ) AS predicted_difference
      FROM aianalyses AS a
      JOIN stocks AS s
        ON s.tickersymbol = a.tickersymbol
      JOIN company AS c
        ON c.companyid = s.companyid
      LEFT JOIN LATERAL (
        SELECT closingprice
        FROM stockprices
        WHERE tickersymbol = a.tickersymbol
        ORDER BY tradingdate DESC
        LIMIT 1
      ) AS p ON TRUE
      WHERE a.modelaccuracy >= $1
        AND (
          $2 = ''
          OR a.recommendation = $2
        )
        AND (
          $3 = ''
          OR c.sector = $3
        )
        AND EXISTS (
          SELECT 1
          FROM revenueanalysis AS ra
          WHERE ra.analysisuuid = a.analysisuuid
        )
      ORDER BY
        a.modelaccuracy DESC,
        a.predictiontimestamp DESC
      LIMIT 100;
    SQL

    select_all(
      sql,
      [
        bind(:min_accuracy, accuracy, :decimal),
        bind(:recommendation, recommendation),
        bind(:sector, sector.to_s)
      ]
    )
  end
end
