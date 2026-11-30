class PasswordHasher
  COST = ActiveModel::SecurePassword.min_cost ? BCrypt::Engine::MIN_COST : BCrypt::Engine.cost

  def self.hash(password)
    BCrypt::Password.create(password, cost: COST).to_s
  end

  def self.matches?(password_hash, password)
    return false if password_hash.blank? || password.blank?

    BCrypt::Password.new(password_hash) == password
  rescue BCrypt::Errors::InvalidHash
    false
  end
end
