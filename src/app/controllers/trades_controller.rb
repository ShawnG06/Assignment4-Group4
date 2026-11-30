class TradesController < ApplicationController
  before_action :authenticate_api_token!

  def create
    attrs = trade_params

    result = TradeService.call(
      email: attrs[:email],
      ticker: attrs[:ticker],
      transaction_type: attrs[:transaction_type],
      quantity: attrs[:quantity],
      price: attrs[:price]
    )

    trade = result[:transaction]

    render json: {
      message: "#{trade.transactiontype} completed",
      transaction: {
        id: trade.id,
        email: trade.email,
        tickersymbol: trade.tickersymbol,
        transactiontype: trade.transactiontype,
        quantity: trade.quantity,
        price: trade.price,
        createdat: trade.createdat
      },
      balance: result[:user].balance,
      cost: result[:cost],
      proceeds: result[:proceeds],
      holding: result[:holding] && {
        email: result[:holding].email,
        tickersymbol: result[:holding].tickersymbol,
        quantity: result[:holding].quantity,
        averageprice: result[:holding].averageprice
      }
    }, status: :created
  end

  private

  def trade_params
    params.permit(
      :email,
      :ticker,
      :transaction_type,
      :quantity,
      :price
    )
  end
end
