# SE3309 – Assignment 4

## Group 4 – PredictaTrade: Stock Trading Platform

### Group Members

- Gomez, Shawn Mackenzie
- Lokotosh, Emil
- Ma, Jolie
- Patel, Saahil Himanshubhai
- Sharif, Samuel Roy

## Project Overview

PredictaTrade is a database-driven web application designed for simulated stock trading and financial research. The application builds upon the relational database designed, normalized, and implemented in the previous SE3309 assignments.

The application allows users to explore stocks, retrieve historical stock prices, view portfolio holdings, examine transaction histories, compare company financial performance, search stored AI analyses, create accounts, and execute simulated BUY and SELL transactions.

The application consists of a Ruby on Rails backend that communicates with a PostgreSQL database and a browser-based frontend implemented using HTML, CSS, and JavaScript.

All financial information and AI analyses are retrieved from existing database records. Trades are simulated, and the application does not execute real financial transactions or generate live AI predictions.

## Technology Stack

- Ruby 3.4.13
- Ruby on Rails 8.1.4.1
- Bundler 4.0.17
- PostgreSQL
- Active Record
- PostgreSQL Ruby database adapter (pg)
- HTML, CSS, and JavaScript
- Puma web server
- bcrypt
- Rack::Attack
- Git and GitHub

The PostgreSQL database dump was generated using PostgreSQL 18.7. PostgreSQL 18 is recommended for compatibility.

## Repository Structure

```text
Assignment4-Group4/
├── README.md
├── .gitignore
├── dump/
│   ├── stock_db.sql
│   └── stock_db_portable.sql
└── src/
    ├── app/
    │   ├── controllers/
    │   ├── models/
    │   ├── queries/
    │   └── services/
    ├── bin/
    ├── config/
    ├── db/
    ├── lib/
    ├── public/
    │   ├── app.html
    │   ├── app.css
    │   └── app.js
    ├── test/
    ├── .env.example
    ├── .ruby-version
    ├── Gemfile
    ├── Gemfile.lock
    └── Rakefile
```

- `src/` – Ruby on Rails application and associated source code.
- `dump/` – PostgreSQL database dumps containing the database schema and populated data.
- `src/app/controllers/` – Handles HTTP requests, input parameters, and JSON responses.
- `src/app/models/` – Represents PostgreSQL relations through Active Record models.
- `src/app/queries/` – Contains SQL queries used to retrieve and analyze database information.
- `src/app/services/` – Contains business logic for account creation and simulated trading.
- `src/public/` – Contains the HTML, CSS, and JavaScript files used by the web interface.
- `src/config/` – Contains application configuration, database connection settings, and routing.
- `src/bin/load_dump` – Helper script for restoring the portable PostgreSQL database dump.
- `src/test/` – Rails testing directory.

## Prerequisites

The following software is required to run the application locally:

- Git
- Ruby, using the version specified in `src/.ruby-version`
- Bundler
- PostgreSQL server
- PostgreSQL command-line tools, including `psql`
- A web browser

pgAdmin 4 is recommended for graphical database administration but is not required to run the application.

Windows developers can use RubyInstaller with Devkit or WSL2 with Ubuntu. A native Windows installation is supported by the setup procedure below.

## Application Setup

### 1. Clone the Repository

Clone the private GitHub repository using the HTTPS or SSH URL provided on the repository page.

```bash
git clone <repository-url>
cd Assignment4-Group4/src
```

### 2. Install Ruby and Application Dependencies

For Windows, install Ruby 3.4.13 with Devkit using RubyInstaller and complete the associated MSYS2 development tool installation.

For Linux or WSL2, install the Ruby version specified in `src/.ruby-version` using an appropriate Ruby version manager.

Verify the Ruby installation:

```bash
ruby -v
gem -v
```

Install the required Bundler version:

```bash
gem install bundler -v 4.0.17
```

From the `src/` directory, install the application dependencies:

```bash
bundle install
```

Verify that the required dependencies and Rails installation are available:

```bash
bundle check
bundle exec rails --version
```

If Bundler encounters permission errors when installing gems into system directories, configure Bundler to install dependencies within the project:

```bash
bundle config set --local path vendor/bundle
bundle install
```

There is no need to create a new Ruby on Rails application.

### 3. Create the PostgreSQL Database

The application uses the PostgreSQL database implemented in Assignment 3.

Two database dumps are included:

- `dump/stock_db.sql` – Original PostgreSQL database dump.
- `dump/stock_db_portable.sql` – Portable version of the database dump intended to simplify restoration under the application database role.

The portable dump is recommended for local setup.

#### Windows and pgAdmin 4

Open pgAdmin 4 and connect to the PostgreSQL server using an administrator account.

Open the Query Tool for the default `postgres` database.

Create the application database role if it does not already exist:

```sql
CREATE ROLE stock_app
WITH LOGIN PASSWORD 'your_password_here';
```

Create the application database by executing the following statement separately:

```sql
CREATE DATABASE stock_trading_a4
OWNER stock_app;
```

Replace the example password with a locally chosen password.

If the database role or database already exists, verify its configuration rather than attempting to recreate it.

#### Linux or WSL2

Alternatively, create the database role and database using the following commands:

```bash
sudo -u postgres createuser -P stock_app
sudo -u postgres createdb -O stock_app stock_trading_a4
```

These steps establish a separate database for Assignment 4 without modifying the existing Assignment 3 database.

### 4. Configure Environment Variables

Navigate to the `src/` directory and create a local `.env` file using `.env.example` as a template.

Windows PowerShell:

```powershell
Copy-Item .env.example .env
```

Linux, WSL2, or Git Bash:

```bash
cp .env.example .env
```

If a `.env` file already exists, it is not necessary to recreate it.

Configure the environment variables as follows:

```env
DB_HOST=localhost
DB_PORT=5432
DB_NAME=stock_trading_a4
DB_USER=stock_app
DB_PASSWORD=your_password_here
DB_TEST_NAME=stock_trading_a4_test
API_TOKEN=dev-change-me
```

The database password must match the password assigned to the `stock_app` PostgreSQL role.

The host and port should be adjusted if the local PostgreSQL installation uses different connection settings.

The API token is used to authorize database-modifying requests, including account creation and simulated trades.

The `.env` file contains local configuration and credentials and must not be committed to GitHub. The `.env.example` file is included in the repository as a configuration template.

### 5. Restore the PostgreSQL Database Dump

Ensure that the PostgreSQL server is running and that the `stock_trading_a4` database has been created.

Verify that the PostgreSQL command-line client is available:

```bash
psql --version
```

If `psql` is not recognized on Windows, add the PostgreSQL installation's `bin` directory to the system PATH.

From the root of the repository, restore the portable database dump:

```bash
psql -h localhost -p 5432 -U stock_app -d stock_trading_a4 -W -v ON_ERROR_STOP=1 -f dump/stock_db_portable.sql
```

Enter the PostgreSQL password when prompted.

The command restores the database tables, constraints, views, and populated data required by the application.

Alternatively, from the `src/` directory, Linux or WSL2 users can use the provided dump restoration helper:

```bash
bash bin/load_dump
```

The database can also be restored using the provided Rails task:

```bash
bundle exec rails db:load_dump
```

Only one restoration method is required.

If a restoration produces a `relation already exists` error, inspect the database to determine whether it has already been populated or partially restored before attempting another import.

Do not restore both database dumps into the same database.

The supplied PostgreSQL dump is the authoritative database schema for the application. Commands such as `rails db:reset` and `rails db:schema:load` should not be used as substitutes for restoring the supplied dump.

### 6. Start the Application

From the `src/` directory, start the Ruby on Rails server:

```bash
bundle exec rails server
```

Once the server has started, open the following URL in a web browser:

**Web application:** http://localhost:3000/

The application is also directly accessible at:

**Frontend:** http://localhost:3000/app.html

The JSON API catalog is accessible at:

**API catalog:** http://localhost:3000/api

The Rails health endpoint is accessible at:

**Health endpoint:** http://localhost:3000/up

The Rails server must remain running while the application is being used.

To stop the server, press `Ctrl+C` in the terminal.

## Application Functionalities

### 1. Explore Stocks

Allows users to search for stocks using ticker symbols or company names. Results can also be filtered by sector and exchange.

The application retrieves matching stock records, associated company information, and available market price information from the database.

### 2. Historical Stock Prices

Allows users to retrieve historical stock prices for a selected ticker symbol and number of trading records.

The results include historical opening, closing, high, and low prices.

### 3. Portfolio Overview

Allows users to retrieve their portfolio information using an account email address.

The portfolio displays account cash balances, stock holdings, invested values, market values, and unrealized returns.

This functionality also provides a means of validating the results of completed BUY and SELL transactions.

### 4. Trade History

Allows users to retrieve historical transactions associated with an account.

Transactions can be filtered by ticker symbol and transaction type, including BUY and SELL.

This functionality provides a record of completed trades and can be used to validate database modifications resulting from simulated trading.

### 5. Sector Revenue Comparison

Allows users to compare company financial performance across sectors.

Users can select a fiscal year, currency, and minimum number of companies per sector.

The application retrieves aggregated financial information, including company counts, total revenues, average revenues, and minimum and maximum revenues.

### 6. Company Revenue Growth

Allows users to examine historical annual revenues for a selected company.

The application retrieves historical financial reports and calculates revenue growth between consecutive fiscal years where the necessary data is available.

This functionality is accessible through the Company financials section of the web application.

### 7. AI Analyses

Allows users to retrieve stored AI analyses associated with stocks and company financial reports.

Users can filter analyses by recommendation, minimum model accuracy, and sector.

The application retrieves existing predictions from the PostgreSQL database rather than generating new predictions in real time.

### 8. Simulated Stock Trading

Allows users to execute simulated BUY and SELL transactions.

Users provide an account email address, ticker symbol, transaction type, quantity, and optionally a price per share.

BUY transactions create or update stock holdings and deduct the appropriate amount from the user's cash balance.

SELL transactions reduce stock holdings and increase the user's cash balance.

When an entire remaining holding is sold, the holding record is removed from the database.

Completed transactions can be verified through the Portfolio and Trade history sections of the application.

### 9. Account Management

Allows users to search for existing accounts, inspect account information, and create new accounts.

Account creation requires an email address, password, role, and starting cash balance.

Newly created accounts can be verified using the account search functionality.

## Database Operations

The application supports all four major categories of database operations.

| Operation | Application Usage |
|---|---|
| SELECT | Retrieves stocks, historical prices, portfolio information, transactions, financial reports, AI analyses, and account information. |
| INSERT | Creates new user accounts, transaction records, and stock holdings. |
| UPDATE | Modifies user balances, holding quantities, and average purchase prices. |
| DELETE | Removes stock holdings when their entire remaining quantity is sold. |

Database modifications performed during simulated trading are grouped within database transactions to maintain consistency between transaction records, account balances, and stock holdings.

## SQL Features

The application demonstrates several relational database and SQL concepts covered throughout the course, including:

- Joins across multiple relations.
- Inner and outer joins.
- Lateral joins and subqueries.
- Aggregate functions including COUNT, SUM, AVG, MIN, and MAX.
- GROUP BY and HAVING clauses.
- EXISTS subqueries.
- Common table expressions.
- Window functions, including LAG for historical revenue comparisons.
- Conditional expressions and calculated values.
- Parameterized SQL queries.
- Database transactions and rollback.
- Row-level locking.
- Primary key, foreign key, and uniqueness constraints.

These features allow the application to retrieve meaningful information from multiple database relations while maintaining database integrity.

## Application Architecture

The application follows a modular structure in which the frontend, HTTP request handling, database queries, and business logic are separated.

The general application workflow is as follows:

1. The user selects a functionality and provides the required inputs through the browser interface.
2. JavaScript collects the input values and sends an HTTP request to the Rails backend.
3. The corresponding Rails controller receives and processes the request.
4. A query class or service class performs the required database retrieval or modification.
5. PostgreSQL executes the database operation.
6. Rails returns the results or an appropriate acknowledgment as JSON.
7. JavaScript displays the returned information or error message through the web interface.

Read operations are primarily implemented through query classes, while account creation and simulated trading are implemented through service classes.

## Application Usage and Demonstration

The supplied database dump includes existing demonstration data, including the following account:

`alice@example.com`

An example stock available in the database is:

`AAPL`

Read-only functionalities can be used without an API token.

To perform database-modifying operations, enter the API token configured in `src/.env` into the API token field in the web application.

For account creation and trading demonstrations, a separate demonstration account can be created to avoid modifying the existing account's data.

Example account information:

| Field | Example Value |
|---|---|
| Email | a4demo@example.com |
| Password | DemoPass123 |
| Role | TRADER |
| Starting balance | 10000.00 |

Use an unused email address if the example account already exists.

The following sequence demonstrates the application's database modification capabilities using a simulated price of 100.00 per share:

| Action | Expected Cash Balance | Expected Holding Quantity |
|---|---:|---:|
| Create account | 10000.00 | 0 |
| BUY 2 AAPL shares | 9800.00 | 2 |
| BUY 1 AAPL share | 9700.00 | 3 |
| SELL 1 AAPL share | 9800.00 | 2 |
| SELL 2 AAPL shares | 10000.00 | 0 |

The initial BUY creates a new holding, the subsequent BUY updates the existing holding, the partial SELL reduces the holding quantity, and the final SELL removes the holding from the database.

All completed trades remain available in the transaction history.

The results of account creation can be verified through account search. The results of simulated trading can be verified through Portfolio and Trade history.

These verification functionalities allow users to confirm successful database modifications directly through the web application.

Account search, Portfolio, and Trade history serve as supplementary validation mechanisms and are not relied upon as independent mandatory functionalities when used to validate another operation.

## API Reference

The Rails backend exposes the following JSON API endpoints.

| Method | Endpoint | Description |
|---|---|---|
| GET | `/stocks` | Search stocks by ticker, company, sector, or exchange. |
| GET | `/stocks/:ticker` | Retrieve historical stock prices. |
| GET | `/portfolio` | Retrieve portfolio information for an account. |
| GET | `/transactions` | Retrieve and filter account transactions. |
| GET | `/financials` | Retrieve sector financial comparisons and company revenue growth. |
| GET | `/analyses` | Retrieve and filter stored AI analyses. |
| GET | `/accounts` | Search existing user accounts. |
| GET | `/accounts/:email` | Retrieve information for a specific account. |
| POST | `/accounts` | Create a new user account. |
| POST | `/trades` | Execute a simulated BUY or SELL transaction. |

### Example Read Requests

The following commands can be executed using Bash, Git Bash, or WSL2 while the Rails server is running.

```bash
curl 'http://localhost:3000/stocks?search=AAPL'
```

```bash
curl 'http://localhost:3000/stocks/AAPL?days=30'
```

```bash
curl 'http://localhost:3000/portfolio?email=alice@example.com'
```

```bash
curl 'http://localhost:3000/transactions?email=alice@example.com'
```

```bash
curl 'http://localhost:3000/financials'
```

```bash
curl 'http://localhost:3000/analyses?min_accuracy=0.50'
```

```bash
curl 'http://localhost:3000/accounts?search=alice'
```

Read requests do not require an API token.

### Example Write Requests

Write requests require an authorization token matching the `API_TOKEN` value configured in `.env`.

Create a new account:

```bash
curl -X POST http://localhost:3000/accounts \
  -H 'Content-Type: application/json' \
  -H 'Authorization: Bearer dev-change-me' \
  -d '{"email":"newtrader@example.com","password":"secret123","role_name":"TRADER","balance":1000}'
```

Execute a simulated BUY transaction:

```bash
curl -X POST http://localhost:3000/trades \
  -H 'Content-Type: application/json' \
  -H 'Authorization: Bearer dev-change-me' \
  -d '{"email":"newtrader@example.com","ticker":"AAPL","transaction_type":"BUY","quantity":1,"price":100}'
```

Execute a simulated SELL transaction:

```bash
curl -X POST http://localhost:3000/trades \
  -H 'Content-Type: application/json' \
  -H 'Authorization: Bearer dev-change-me' \
  -d '{"email":"newtrader@example.com","ticker":"AAPL","transaction_type":"SELL","quantity":1,"price":100}'
```

Replace the example token with the locally configured API token if a different value is used.

These API requests are provided as supplementary documentation. All primary application functionalities are accessible through the browser-based interface.

## Input Validation and Error Handling

The application incorporates frontend and backend input validation to ensure that submitted values are appropriate for the corresponding operation.

Validation and error-handling mechanisms include:

- Required input fields.
- Account email validation.
- Password length requirements.
- Duplicate account prevention.
- Validation of account roles.
- Validation of stock ticker symbols.
- Validation of transaction types and quantities.
- Prevention of purchases exceeding available cash balances.
- Prevention of sales exceeding available stock holdings.
- Database constraint enforcement.
- Appropriate responses to invalid requests and database errors.

Invalid requests are handled through application error responses so that the user can correct the input and continue using the application.

Database transactions ensure that related database modifications are committed together or rolled back when an operation cannot be completed successfully.

## Security

The application incorporates the following security measures:

- API token authentication for write operations.
- bcrypt password hashing for newly created accounts.
- Parameterized SQL queries to protect against SQL injection.
- Strong parameter handling.
- Request rate limiting through Rack::Attack.
- Hardened application headers, logs, and error handling.
- Environment variables for database credentials and API tokens.
- Database constraints to maintain data integrity.

The application is intended for educational use and local demonstration. The shared API token is not a complete production-level user authentication and authorization system.

Private credentials and local environment configuration must not be committed to the repository.

## Troubleshooting

| Problem | Solution |
|---|---|
| Ruby or Bundler is not recognized | Verify the installation and PATH configuration, then reopen the terminal. |
| Bundler cannot write to system Ruby directories | Run `bundle config set --local path vendor/bundle` followed by `bundle install`. |
| PostgreSQL connection refused | Ensure the PostgreSQL server is running and that the configured host and port are correct. |
| PostgreSQL service is stopped on Linux | Run `sudo systemctl start postgresql`. |
| PostgreSQL password authentication failed | Verify that the password in `.env` matches the password assigned to the `stock_app` database role. |
| `psql` is not recognized | Add the PostgreSQL installation's `bin` directory to PATH. |
| Relation does not exist | Verify that the portable database dump has been restored into the database specified in `.env`. |
| Relation already exists during restoration | Inspect the target database before attempting another restoration. |
| Database dump syntax or compatibility error | Use a compatible PostgreSQL server and PostgreSQL command-line client. |
| HTTP 401 during account creation or trading | Enter the correct API token or provide the correct authorization header. |
| Password too short | Use a password containing at least eight characters when creating an account. |
| Frontend changes are not visible | Perform a hard browser refresh using Ctrl+Shift+R. |
| Port 3000 is already in use | Stop the conflicting application or start Rails using `bundle exec rails server -p 3001`. |

## Database Dump and Submission

The PostgreSQL database dumps are located in the `dump/` directory, while all application source code is located in the `src/` directory.

The portable database dump contains the schema and populated data necessary to initialize the application database.

Locally generated demonstration accounts, test transactions, environment files, and credentials are not required in the submitted database dump.

The project is maintained in the private `Assignment4-Group4` GitHub repository. The final submission consists of the completed repository downloaded as a ZIP file from GitHub and uploaded to Brightspace.

All group members and the assigned teaching assistant must have the appropriate repository access.