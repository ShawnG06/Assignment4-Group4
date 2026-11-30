class AccountsController < ApplicationController
  before_action :authenticate_api_token!, only: :create

  def index
    search = params.fetch(:search, "").to_s
    accounts = AccountQuery.new.search(search: search)

    render json: {
      filters: { search: search },
      count: accounts.size,
      accounts: accounts
    }
  end

  def show
    email = params[:id].to_s.strip.downcase
    account = AccountQuery.new.find(email: email)

    unless account
      render json: { error: "No account found for #{email}" }, status: :not_found
      return
    end

    render json: {
      account: account,
      summary: PortfolioQuery.new.summary(email: email)
    }
  end

  def create
    attrs = account_params

    result = CreateUserService.call(
      email: attrs[:email],
      password: attrs[:password],
      role_name: attrs[:role_name],
      balance: attrs[:balance].presence || 0
    )

    user = result[:user]

    render json: {
      message: "Created account #{user.email}",
      account: AccountQuery.new.find(email: user.email)
    }, status: :created
  end

  private

  def account_params
    params.permit(
      :email,
      :password,
      :role_name,
      :balance
    )
  end
end
