require "rails_helper"

RSpec.describe WeatherCheck do
  let(:space) { create(:space, latitude: 52.52, longitude: 13.4) }
  let(:frosty) { { date: Date.today + 1, min_temp_c: 1, max_temp_c: 8, rain_mm: 0, wind_kmh: 5 } }

  before do
    plan = create(:plan, space: space)
    create(:planting, plan: plan, crop: create(:crop, name: "Basil", min_temp_c: 10, max_temp_c: 35))
  end

  it "gets the forecast for the space and creates the alerts" do
    forecast = instance_double(WeatherForecast, call: frosty)
    allow(WeatherForecast).to receive(:new).with(latitude: 52.52, longitude: 13.4).and_return(forecast)

    alerts = described_class.new(space).call

    expect(alerts.map(&:title)).to eq(["Cold night ahead (1 °C): protect your basil"])
  end

  it "finds the location first when the space doesn't have one yet" do
    space.update_columns(latitude: nil, longitude: nil)
    locator = instance_double(CityLocator, call: { latitude: 48.1, longitude: 11.6 })
    allow(CityLocator).to receive(:new).and_return(locator)
    allow(WeatherForecast).to receive(:new).and_return(instance_double(WeatherForecast, call: nil))

    described_class.new(space).call

    expect(space.reload).to have_attributes(latitude: 48.1, longitude: 11.6)
    expect(WeatherForecast).to have_received(:new).with(latitude: 48.1, longitude: 11.6)
  end

  it "returns no alerts when there is no forecast" do
    allow(WeatherForecast).to receive(:new).and_return(instance_double(WeatherForecast, call: nil))

    expect(described_class.new(space).call).to eq([])
  end
end
