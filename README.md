# SE3309 — Assignment 4

## Group 4 — Stock Trading Platform
Shawn 

## Technology Stack

- Ruby
- Ruby on Rails 8.1
- PostgreSQL
- Active Record
- ERB
- Hotwire (Turbo and Stimulus)
- HTML and CSS

## Repository Structure

- `src/` — Ruby on Rails application and source code
- `dump/` — PostgreSQL database dump

## Prerequisites

- Ruby (version specified in `src/.ruby-version`)
- Bundler
- PostgreSQL
- Git

Windows developers are recommended to use WSL2 with Ubuntu.

## Initial Setup

Clone the repository:

```bash
git clone <repository-url>
cd Assignment4-Group4/src
```

Install Ruby dependencies:

```bash
bundle install
```

Verify the installation:

```bash
bundle check
bin/rails --version
```

## Database Setup

The PostgreSQL dump from Assignment 3 is located at:

`dump/stock_db.sql`

---

## Current backend

The backend is a **JSON API** (no UI in this repo). Features:

1. Search stocks + historic price history  
2. View portfolio holdings / summary  
3. View trade history  
4. Sector revenue comparison + company growth  
5. AI analysis search (linked to revenue reports)  
6. Place BUY/SELL trades  
7. Search / show / create accounts  

Demo account in the dump: **`alice@example.com`**

### Extra setup notes

1. Create DB user/database (skip if they already exist):

```bash
sudo -u postgres createuser -P stock_app
sudo -u postgres createdb -O stock_app stock_trading_a4
```

2. Copy env and edit passwords/token:

```bash
cp .env.example .env
```

```env
DB_HOST=localhost
DB_PORT=5432
DB_NAME=stock_trading_a4
DB_USER=stock_app
DB_PASSWORD=your_password_here
API_TOKEN=dev-change-me
```

3. On system Ruby (e.g. Arch), install gems into the project to avoid permission errors:

```bash
bundle config set --local path 'vendor/bundle'
bundle install
```

4. Load the portable dump:

```bash
bin/load_dump
# or: bundle exec rails db:load_dump
```

Dump file used by the helper: `dump/stock_db_portable.sql`

If you get `relation already exists`, the dump is already loaded. To reset:

```bash
sudo -u postgres dropdb stock_trading_a4
sudo -u postgres createdb -O stock_app stock_trading_a4
bin/load_dump
```

5. Start the API:

```bash
bundle exec rails server
```

Catalog: [http://localhost:3000/](http://localhost:3000/)

### Example requests

Reads (no token):

```bash
curl 'http://localhost:3000/stocks?search=AAPL'
curl 'http://localhost:3000/portfolio?email=alice@example.com'
curl 'http://localhost:3000/transactions?email=alice@example.com'
curl 'http://localhost:3000/financials'
curl 'http://localhost:3000/analyses?min_accuracy=0.50'
curl 'http://localhost:3000/accounts?search=alice'
```

Writes (token required — must match `API_TOKEN` in `.env`):

```bash
curl -X POST http://localhost:3000/trades \
  -H 'Content-Type: application/json' \
  -H 'Authorization: Bearer dev-change-me' \
  -d '{"email":"alice@example.com","ticker":"AAPL","transaction_type":"BUY","quantity":1}'

curl -X POST http://localhost:3000/accounts \
  -H 'Content-Type: application/json' \
  -H 'Authorization: Bearer dev-change-me' \
  -d '{"email":"newtrader@example.com","password":"secret123","role_name":"TRADER","balance":1000}'
```

### Security

1. API tokens on writes, 2. bcrypt passwords, 3. rate limiting, 4. strong params, and 5. hardened headers/logs/errors.

### Common problems

| Problem | Fix |
|---------|-----|
| Bundler can't write under `/usr/lib/ruby` | `bundle config set --local path 'vendor/bundle'` then `bundle install` |
| Postgres connection refused | `sudo systemctl start postgresql` |
| `401` on POST | Send `Authorization: Bearer <API_TOKEN>` |
| Password too short | Use at least 8 characters when creating accounts |

### Backend layout

- `src/app/queries/` — SQL reads  
- `src/app/services/` — trades / account creation  
- `src/app/controllers/` — JSON endpoints  
- `src/bin/load_dump` — dump loader  
