# Safety net: specs never call the real Open-Meteo API (weather, city lookup).
# Specs that test those services return a fake answer from OpenMeteo.get_json themselves.
RSpec.configure do |config|
  config.before do
    allow(OpenMeteo).to receive(:get_json).and_raise(OpenMeteo::Error, "Real web calls are disabled in specs")
  end
end
