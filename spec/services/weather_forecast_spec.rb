require "rails_helper"

RSpec.describe WeatherForecast do
  let(:answer) do
    { "daily" => { "time" => %w[2027-04-10 2027-04-11],
                   "temperature_2m_min" => [5.1, 1.2], "temperature_2m_max" => [14.0, 16.5],
                   "precipitation_sum" => [0.0, 3.2], "wind_speed_10m_max" => [12.0, 55.0] } }
  end

  it "returns tomorrow's low, high, rain and wind (the low is roughly tonight's coldest hour)" do
    allow(OpenMeteo).to receive(:get_json)
      .with(OpenMeteo::FORECAST_URL, hash_including(latitude: 52.52, longitude: 13.4, forecast_days: 2))
      .and_return(answer)

    expect(described_class.new(latitude: 52.52, longitude: 13.4).call)
      .to eq(date: Date.new(2027, 4, 11), min_temp_c: 1.2, max_temp_c: 16.5, rain_mm: 3.2, wind_kmh: 55.0)
  end

  it "returns nil without coordinates, without asking" do
    expect(described_class.new(latitude: nil, longitude: nil).call).to be_nil
    expect(OpenMeteo).not_to have_received(:get_json)
  end

  it "returns nil when the service can't be reached or answers strangely" do
    expect(described_class.new(latitude: 52.52, longitude: 13.4).call).to be_nil

    allow(OpenMeteo).to receive(:get_json).and_return({ "daily" => {} })
    expect(described_class.new(latitude: 52.52, longitude: 13.4).call).to be_nil
  end
end
