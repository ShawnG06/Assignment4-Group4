class PortfoliosController < ApplicationController
  def show
    email = params[:email].to_s.strip.downcase

    if email.blank?
      render json: { error: "email is required" }, status: :unprocessable_entity
      return
    end

    summary = PortfolioQuery.new.summary(email: email)
    unless summary
      render json: { error: "No account found for #{email}" }, status: :not_found
      return
    end

    render json: {
      summary: summary,
      holdings: PortfolioQuery.new.holdings(email: email)
    }
  end
end
