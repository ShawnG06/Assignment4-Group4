class ApplicationQuery
  private

  def execute(sql, binds = [])
    ApplicationRecord.with_connection do |connection|
      connection.exec_query(
        sql,
        self.class.name,
        binds
      )
    end
  end

  def select_all(sql, binds = [])
    execute(
      sql,
      binds
    ).to_a
  end

  def select_one(sql, binds = [])
    select_all(sql, binds).first
  end

  def bind(name, value, type = :string)
    ActiveRecord::Relation::QueryAttribute.new(
      name.to_s,
      value,
      ActiveRecord::Type.lookup(type)
   )
  end

  def search_pattern(value)
    escaped = ActiveRecord::Base.sanitize_sql_like(
      value.to_s.strip
    )
    "%#{escaped}%"
  end
end
