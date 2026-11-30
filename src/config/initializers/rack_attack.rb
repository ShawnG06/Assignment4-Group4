class Rack::Attack
  ### Throttle abusive clients by IP

  throttle("req/ip", limit: 120, period: 1.minute) do |req|
    req.ip unless req.path == "/up"
  end

  # Writes are more expensive / sensitive.
  throttle("writes/ip", limit: 20, period: 1.minute) do |req|
    req.ip if req.post? && (req.path == "/trades" || req.path == "/accounts")
  end

  throttle("trades/ip", limit: 10, period: 1.minute) do |req|
    req.ip if req.post? && req.path == "/trades"
  end

  self.throttled_responder = lambda do |_request|
    [
      429,
      { "Content-Type" => "application/json" },
      [{ error: "Too many requests. Try again later." }.to_json]
    ]
  end
end

Rails.application.config.middleware.use Rack::Attack
