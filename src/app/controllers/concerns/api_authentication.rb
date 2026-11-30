module ApiAuthentication
  extend ActiveSupport::Concern

  private

  def authenticate_api_token!
    expected = ENV["API_TOKEN"].to_s
    if expected.blank?
      render json: {
        error: "Server API_TOKEN is not configured"
      }, status: :service_unavailable
      return
    end

    provided = bearer_token.presence || request.headers["X-API-Key"].to_s
    unless ActiveSupport::SecurityUtils.secure_compare(provided, expected)
      render json: { error: "Unauthorized" }, status: :unauthorized
    end
  end

  def bearer_token
    header = request.headers["Authorization"].to_s
    return if header.blank?

    scheme, token = header.split(" ", 2)
    return unless scheme&.casecmp("Bearer")&.zero?

    token.to_s
  end
end
