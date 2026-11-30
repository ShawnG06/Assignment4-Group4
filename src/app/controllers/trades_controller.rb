class TradesController < ApplicationController
  def create
    result = TradeService.call(
      email: params[:email],
      ticker: params[:ticker],
      transaction_type: params[:transaction_type],
      quantity: params[:quantity],
      price: params[:price]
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
end
