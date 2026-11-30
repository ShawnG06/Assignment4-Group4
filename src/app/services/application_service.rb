class ApplicationService
  class Error < StandardError; end

  def self.call(...)
    new(...).call
  end
end
