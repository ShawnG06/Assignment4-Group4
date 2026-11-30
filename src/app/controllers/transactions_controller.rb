class TransactionsController < ApplicationController
  def index
    email = params[:email].to_s.strip.downcase
    ticker = params[:ticker].to_s
    type = params[:type].to_s

    if email.blank?
      render json: { error: "email is required" }, status: :unprocessable_entity
      return
    end

    unless AccountQuery.new.find(email: email)
      render json: { error: "No account found for #{email}" }, status: :not_found
      return
    end

    transactions = TransactionQuery.new.history(
      email: email,
      ticker: ticker,
      type: type
    )

    render json: {
      filters: { email: email, ticker: ticker, type: type },
      count: transactions.size,
      transactions: transactions
    }
  end
end
