class HomeController < ApplicationController
  def index
    render json: {
      application: "Stock Trading Platform API",
      group: 4,
      security: {
        write_auth: "POST /trades and POST /accounts require Authorization: Bearer <API_TOKEN> or X-API-Key",
        rate_limiting: "Enabled via rack-attack",
        passwords: "New accounts store bcrypt password hashes"
      },
      endpoints: [
        { name: "Search stocks", method: "GET", path: "/stocks?search=&sector=&exchange=" },
        { name: "Stock price history", method: "GET", path: "/stocks/:ticker?days=30" },
        { name: "Portfolio", method: "GET", path: "/portfolio?email=" },
        { name: "Trade history", method: "GET", path: "/transactions?email=&ticker=&type=" },
        { name: "Sector revenue comparison", method: "GET", path: "/financials?fiscal_year=&currency=USD&min_companies=1&company_id=" },
        { name: "AI analyses", method: "GET", path: "/analyses?recommendation=&min_accuracy=0.50&sector=" },
        { name: "Place trade", method: "POST", path: "/trades", auth: true, body: %w[email ticker transaction_type quantity price] },
        { name: "Search accounts", method: "GET", path: "/accounts?search=" },
        { name: "Show account", method: "GET", path: "/accounts/:email" },
        { name: "Create account", method: "POST", path: "/accounts", auth: true, body: %w[email password role_name balance] }
      ],
      demo_account: "alice@example.com"
    }
  end
end
