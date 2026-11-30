namespace :db do
  desc "Create the app database (if needed) and load ../dump/stock_db_portable.sql"
  task load_dump: :environment do
    dump = Rails.root.join("..", "dump", "stock_db_portable.sql")
    abort "Dump not found at #{dump}" unless dump.exist?

    config = ActiveRecord::Base.connection_db_config.configuration_hash
    database = config.fetch(:database)
    host = config[:host] || "localhost"
    port = (config[:port] || 5432).to_s
    username = config[:username].to_s
    password = config[:password].to_s

    env = password.empty? ? {} : { "PGPASSWORD" => password }

    puts "Ensuring database #{database} exists..."
    system(env, "createdb", "-h", host, "-p", port, "-U", username, database)

    puts "Loading #{dump}..."
    success = system(
      env,
      "psql",
      "-h", host,
      "-p", port,
      "-U", username,
      "-d", database,
      "-v", "ON_ERROR_STOP=1",
      "-f", dump.to_s
    )

    abort "Failed to load dump" unless success
    puts "Dump loaded successfully."
  end
end
