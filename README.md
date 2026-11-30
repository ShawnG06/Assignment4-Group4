# SE3309 — Assignment 4

## Group 4 — Stock Trading Platform

## Technology Stack

- Ruby / Ruby on Rails 8.1
- PostgreSQL
- Active Record + raw SQL query objects
- JSON API (no frontend UI in this repo)

## Repository Structure

- `src/` — Rails API application
- `dump/` — PostgreSQL dump from Assignment 3

## Backend features

1. Search stocks + historic price history
2. View portfolio holdings / summary
3. View trade history
4. Sector revenue comparison + company growth
5. AI analysis search (requires `revenueanalysis` link)
6. Place BUY/SELL trade (modifies transactions, holdings, balance)
7. Create / search accounts

Demo account from the dump: `alice@example.com`

## Security

- **API token** required for write endpoints (`POST /trades`, `POST /accounts`) via `Authorization: Bearer <API_TOKEN>` or `X-API-Key`
- **bcrypt** password hashing for newly created accounts (min 8 characters)
- **rack-attack** rate limiting (global + write/trade throttles)
- **Strong params** on write controllers
- **Security headers** (`X-Content-Type-Options`, `X-Frame-Options`, CSP, `Cache-Control: no-store`)
- **Log filtering** for passwords/tokens
- **DB error details** only exposed in local environments
- SQL uses bound parameters (no string-interpolated user input)

## Prerequisites

- Ruby (see `src/.ruby-version`)
- Bundler
- PostgreSQL
- Git

## Setup

```bash
cd Assignment4-Group4/src
cp .env.example .env
# edit .env with your DB_USER / DB_PASSWORD / API_TOKEN

bundle config set --local path 'vendor/bundle'
bundle install
bin/load_dump
bundle exec rails server
```

API catalog: `GET http://localhost:3000/`

## Example requests

```bash
curl 'http://localhost:3000/stocks?search=AAPL'
curl 'http://localhost:3000/portfolio?email=alice@example.com'
curl 'http://localhost:3000/transactions?email=alice@example.com'
curl 'http://localhost:3000/financials'
curl 'http://localhost:3000/analyses?min_accuracy=0.50'

curl -X POST http://localhost:3000/trades \
  -H 'Content-Type: application/json' \
  -H 'Authorization: Bearer dev-change-me' \
  -d '{"email":"alice@example.com","ticker":"AAPL","transaction_type":"BUY","quantity":1}'

curl 'http://localhost:3000/accounts?search=alice'

curl -X POST http://localhost:3000/accounts \
  -H 'Content-Type: application/json' \
  -H 'Authorization: Bearer dev-change-me' \
  -d '{"email":"newtrader@example.com","password":"secret123","role_name":"TRADER","balance":1000}'
```

## Backend layout

- `app/queries/` — parameterized SQL for reads
- `app/services/` — transactional writes (`TradeService`, `CreateUserService`, `PasswordHasher`)
- `app/controllers/` — JSON endpoints for each feature
- `app/controllers/concerns/api_authentication.rb` — write-endpoint token checks
