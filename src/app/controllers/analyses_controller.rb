class AnalysesController < ApplicationController
  def index
    recommendation = params[:recommendation].to_s
    min_accuracy = params[:min_accuracy].presence || "0.50"
    sector = params[:sector].to_s

    analyses = AnalysisQuery.new.search(
      recommendation: recommendation,
      min_accuracy: min_accuracy,
      sector: sector
    )

    render json: {
      filters: {
        recommendation: recommendation,
        min_accuracy: min_accuracy,
        sector: sector
      },
      count: analyses.size,
      analyses: analyses,
      sectors: StockSearchQuery.new.sectors
    }
  end
end
