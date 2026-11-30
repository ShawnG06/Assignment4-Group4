class ApplicationController < ActionController::API
  include ApiAuthentication


  rescue_from ArgumentError, with: :handle_user_facing_error
  rescue_from ApplicationService::Error, with: :handle_user_facing_error
  rescue_from ActiveRecord::StatementInvalid, with: :handle_database_error

  before_action :set_security_headers

  private

  def set_security_headers
    response.set_header("X-Content-Type-Options", "nosniff")
    response.set_header("X-Frame-Options", "DENY")
    response.set_header("Referrer-Policy", "no-referrer")
    response.set_header("Cache-Control", "no-store")
    response.set_header(
      "Content-Security-Policy",
      "default-src 'none'; frame-ancestors 'none'; base-uri 'none'"
    )
  end

  def handle_user_facing_error(error)
    render json: { error: error.message }, status: :unprocessable_entity
  end

  def handle_database_error(error)
    payload = { error: "A database error occurred" }
    if Rails.env.local?
      payload[:detail] = error.cause&.message || error.message
    end
    render json: payload, status: :unprocessable_entity
  end
end
