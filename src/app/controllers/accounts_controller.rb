class AccountsController < ApplicationController
  def index
    search = params[:search].to_s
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
    result = CreateUserService.call(
      email: params[:email],
      password: params[:password],
      role_name: params[:role_name],
      balance: params[:balance].presence || 0
    )

    user = result[:user]

    render json: {
      message: "Created account #{user.email}",
      account: AccountQuery.new.find(email: user.email)
    }, status: :created
  end
end
