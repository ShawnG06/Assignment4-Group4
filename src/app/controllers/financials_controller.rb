class FinancialsController < ApplicationController
  def index
    query = FinancialQuery.new
    fiscal_years = query.fiscal_years
    fiscal_year = params[:fiscal_year].presence || fiscal_years.first
    min_companies = params[:min_companies].presence || 1
    currency = params[:currency].presence || "USD"
    company_id = params[:company_id]

    payload = {
      filters: {
        fiscal_year: fiscal_year,
        min_companies: min_companies,
        currency: currency,
        company_id: company_id
      },
      fiscal_years: fiscal_years,
      companies: query.companies,
      sectors: []
    }

    if fiscal_year.present?
      payload[:sectors] = query.sector_comparison(
        fiscal_year: fiscal_year,
        min_companies: min_companies,
        currency: currency
      )
    end

    if company_id.present?
      payload[:growth] = query.company_growth(
        company_id: company_id,
        currency: currency
      )
    end

    render json: payload
  end
end
