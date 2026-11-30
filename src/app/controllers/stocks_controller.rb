class StocksController < ApplicationController
  def index
    stocks = StockSearchQuery.new.search(
      search: params[:search].to_s,
      sector: params[:sector].to_s,
      exchange: params[:exchange].to_s
    )

    render json: {
      filters: {
        search: params[:search].to_s,
        sector: params[:sector].to_s,
        exchange: params[:exchange].to_s
      },
      count: stocks.size,
      stocks: stocks,
      sectors: StockSearchQuery.new.sectors,
      exchanges: StockSearchQuery.new.exchanges
    }
  end

  def show
    ticker = params[:id].to_s.upcase
    days = params[:days].presence || 30
    stock = StockSearchQuery.new.find(ticker: ticker)

    unless stock
      render json: { error: "Stock #{ticker} was not found" }, status: :not_found
      return
    end

    render json: {
      stock: stock,
      days: days.to_i,
      prices: StockSearchQuery.new.price_history(ticker: ticker, days: days)
    }
  end
end
