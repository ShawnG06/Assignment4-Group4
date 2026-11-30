class CreateUserService < ApplicationService
  MIN_PASSWORD_LENGTH = 8

  def initialize(email:, password:, role_name:, balance: 0)
    @email = email.to_s.strip.downcase
    @password = password.to_s
    @role_name = role_name.to_s.strip
    @balance = BigDecimal(balance.to_s)
  end

  def call
    validate_inputs!

    ApplicationRecord.transaction do
      Role.find_by!(rolename: @role_name)

      user = User.create!(
        email: @email,
        passwordhash: PasswordHasher.hash(@password),
        balance: @balance,
        rolename: @role_name,
        createdat: Time.current,
        assigneddate: Date.current
      )

      { user: user }
    end
  rescue ActiveRecord::RecordNotFound
    raise Error, "Role '#{@role_name}' does not exist"
  rescue ActiveRecord::RecordNotUnique, ActiveRecord::RecordInvalid => e
    message =
      if e.respond_to?(:record) && e.record
        e.record.errors.full_messages.to_sentence
      else
        "A user with that email already exists"
      end
    raise Error, message
  rescue ActiveRecord::StatementInvalid => e
    raise Error, "Database rejected the user: #{e.cause&.message || e.message}"
  end

  private

  def validate_inputs!
    raise Error, "Email is required" if @email.blank?
    raise Error, "Password is required" if @password.blank?
    raise Error, "Password must be at least #{MIN_PASSWORD_LENGTH} characters" if @password.length < MIN_PASSWORD_LENGTH
    raise Error, "Role is required" if @role_name.blank?
    raise Error, "Balance cannot be negative" if @balance.negative?
  end
end
