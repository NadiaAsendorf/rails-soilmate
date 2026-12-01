# Enables one-line matchers like `it { should belong_to(:user) }`
Shoulda::Matchers.configure do |config|
  config.integrate do |with|
    with.test_framework :rspec
    with.library :rails
  end
end
