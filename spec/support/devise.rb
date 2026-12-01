# Lets request specs log a user in with `sign_in user`
RSpec.configure do |config|
  config.include Devise::Test::IntegrationHelpers, type: :request
end
