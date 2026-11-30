class ApplicationController < ActionController::API
  rescue_from ArgumentError, with: :handle_user_facing_error
  rescue_from ApplicationService::Error, with: :handle_user_facing_error
  rescue_from ActiveRecord::StatementInvalid, with: :handle_database_error

  private

  def handle_user_facing_error(error)
    render json: { error: error.message }, status: :unprocessable_entity
  end

  def handle_database_error(error)
    render json: {
      error: "A database error occurred",
      detail: error.cause&.message || error.message
    }, status: :unprocessable_entity
  end
end
