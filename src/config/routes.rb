Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

 root to: redirect("/app.html")
 get "api", to: "home#index"

  resources :stocks, only: %i[index show]
  resource :portfolio, only: :show
  resources :transactions, only: :index
  resources :financials, only: :index
  resources :analyses, only: :index
  resources :trades, only: :create
  # Allow dots in email primary keys (otherwise ".com" is treated as a format).
  resources :accounts, only: %i[index show create], constraints: { id: /[^\/]+/ }
end
