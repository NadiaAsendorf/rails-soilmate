require "rails_helper"

RSpec.describe WeatherNow do
  # A short version of what Open-Meteo sends back: the weather now and today's forecast
  let(:answer) do
    {
      "current" => { "temperature_2m" => 12.4, "weather_code" => 2 },
      "daily" => {
        "time" => %w[2027-04-10],
        "temperature_2m_max" => [15.2],
        "temperature_2m_min" => [6.1],
        "precipitation_probability_max" => [40]
      }
    }
  end

  subject(:weather) { described_class.new(latitude: 52.52, longitude: 13.4).call }

  before do
    allow(OpenMeteo).to receive(:get_json)
      .with(OpenMeteo::FORECAST_URL,
            hash_including(latitude: 52.52, longitude: 13.4, current: "temperature_2m,weather_code", forecast_days: 1))
      .and_return(answer)
  end

  it "gives the temperature and the sky right now, rounded like on a phone" do
    expect(weather).to include(temp_c: 12, condition: "Partly cloudy", icon: :cloud_sun)
  end

  it "gives today's high, low and chance of rain" do
    expect(weather).to include(high_c: 15, low_c: 6, rain_chance: 40)
  end

  it "understands the weather codes, from clear sky to thunderstorm" do
    expect(described_class.condition_for(0)).to eq(["Clear", :sun])
    expect(described_class.condition_for(3)).to eq(["Cloudy", :cloud])
    expect(described_class.condition_for(45)).to eq(["Fog", :fog])
    expect(described_class.condition_for(61)).to eq(["Rain", :rain])
    expect(described_class.condition_for(73)).to eq(["Snow", :snow])
    expect(described_class.condition_for(95)).to eq(["Thunderstorm", :storm])
  end

  it "returns nil without coordinates, without asking" do
    expect(described_class.new(latitude: nil, longitude: nil).call).to be_nil
  end

  it "returns nil when Open-Meteo can't be reached, so the page still works" do
    allow(OpenMeteo).to receive(:get_json).and_raise(OpenMeteo::Error, "timeout")

    expect(weather).to be_nil
  end

  it "returns nil when Open-Meteo answers something unexpected" do
    allow(OpenMeteo).to receive(:get_json).and_return({ "current" => {} })

    expect(weather).to be_nil
  end
end
