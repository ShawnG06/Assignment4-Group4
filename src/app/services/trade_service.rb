class TradeService < ApplicationService
  def initialize(email:, ticker:, transaction_type:, quantity:, price: nil)
    @email = email.to_s.strip.downcase
    @ticker = ticker.to_s.strip.upcase
    @transaction_type = transaction_type.to_s.strip.upcase
    @quantity = BigDecimal(quantity.to_s)
    @price = price.present? ? BigDecimal(price.to_s) : nil
  end

  def call
    validate_inputs!

    ApplicationRecord.transaction do
      user = User.lock.find_by!(email: @email)
      stock = Stock.find_by!(tickersymbol: @ticker)
      trade_price = resolve_price!

      case @transaction_type
      when "BUY"
        execute_buy!(user, stock, trade_price)
      when "SELL"
        execute_sell!(user, stock, trade_price)
      else
        raise Error, "Transaction type must be BUY or SELL"
      end
    end
  rescue ActiveRecord::RecordNotFound => e
    raise Error, e.message

  rescue ActiveRecord::RecordInvalid => e
    raise Error, e.record.errors.full_messages.to_sentence
  rescue ActiveRecord::StatementInvalid => e
    raise Error, "Database rejected the trade: #{e.cause&.message || e.message}"
  end

  private

  def validate_inputs!
    raise Error, "Email is required" if @email.blank?
    raise Error, "Ticker is required" if @ticker.blank?
    raise Error, "Quantity must be greater than 0" unless @quantity.positive?
    raise Error, "Price must be greater than 0" if @price && !@price.positive?
  end

  def resolve_price!
    return @price if @price

    latest = StockSearchQuery.new.latest_price(ticker: @ticker)
    raise Error, "No historic price found for #{@ticker}" unless latest

    BigDecimal(latest["closingprice"].to_s)
  end

  def execute_buy!(user, stock, trade_price)
    cost = (@quantity * trade_price).round(2)
    raise Error, "Insufficient balance (need #{cost})" if user.balance < cost

    transaction = create_transaction!(user, stock, trade_price)
    holding = Holding.lock.find_or_initialize_by(
      email: user.email,
      tickersymbol: stock.tickersymbol
    )

    if holding.new_record?
      holding.quantity = @quantity
      holding.averageprice = trade_price
      holding.holdingname = "#{stock.tickersymbol} position"
    else
      total_cost = (holding.quantity * holding.averageprice) + (@quantity * trade_price)
      new_quantity = holding.quantity + @quantity
      holding.quantity = new_quantity
      holding.averageprice = (total_cost / new_quantity).round(4)
    end

    holding.save!
    user.update!(balance: user.balance - cost)

    {
      transaction: transaction,
      holding: holding,
      user: user,
      cost: cost
    }
  end

  def execute_sell!(user, stock, trade_price)
    holding = Holding.lock.find_by(
      email: user.email,
      tickersymbol: stock.tickersymbol
    )
    raise Error, "No holding found for #{@ticker}" unless holding
    raise Error, "Insufficient shares to sell" if holding.quantity < @quantity

    proceeds = (@quantity * trade_price).round(2)
    transaction = create_transaction!(user, stock, trade_price)

    holding.quantity = holding.quantity - @quantity
    if holding.quantity.zero?
      holding.destroy!
    else
      holding.save!
    end

    user.update!(balance: user.balance + proceeds)

    {
      transaction: transaction,
      holding: holding.destroyed? ? nil : holding,
      user: user,
      proceeds: proceeds
    }
  end

  def create_transaction!(user, stock, trade_price)
    Transaction.create!(
      email: user.email,
      tickersymbol: stock.tickersymbol,
      transactiontype: @transaction_type,
      quantity: @quantity,
      price: trade_price,
      createdat: Time.current
    )
  end
end
