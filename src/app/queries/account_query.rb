class AccountQuery < ApplicationQuery
def find(email:)
  sql = <<~SQL
    SELECT
      email,
      balance,
      rolename,
      createdat,
      assigneddate

    FROM users

    WHERE email = $1;
  SQL

  select_one(
    sql,
    [bind(:email, email)]
  )
end

def search(search: "")
  sql = <<~SQL
    SELECT
      u.email,
      u.balance,
      u.rolename,

      COUNT(
        h.tickersymbol
      ) AS holding_count

    FROM users AS u

    LEFT JOIN holdings AS h
      ON h.email = u.email
      AND h.quantity > 0

    WHERE u.email ILIKE $1

    GROUP BY
      u.email,
      u.balance,
      u.rolename

    ORDER BY u.email
    LIMIT 50;
  SQL

  select_all(
    sql,
    [bind(:search, search_pattern(search))]
  )
end
end
