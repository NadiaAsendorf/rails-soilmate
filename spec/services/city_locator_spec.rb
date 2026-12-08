require "rails_helper"

RSpec.describe CityLocator do
  it "finds the coordinates and the country of a city" do
    allow(OpenMeteo).to receive(:get_json)
      .with(OpenMeteo::GEOCODING_URL, hash_including(name: "Berlin", count: 1))
      .and_return("results" => [{ "name" => "Berlin", "latitude" => 52.52437, "longitude" => 13.41053,
                                  "country_code" => "DE", "country" => "Germany" }])

    expect(described_class.new("Berlin").call)
      .to eq(latitude: 52.52437, longitude: 13.41053, country_code: "DE", country_name: "Germany")
  end

  it "returns nil for a city it can't find" do
    allow(OpenMeteo).to receive(:get_json).and_return({})

    expect(described_class.new("Atlantis").call).to be_nil
  end

  it "returns nil when the service can't be reached" do
    expect(described_class.new("Berlin").call).to be_nil # the spec safety net makes the call fail
  end

  it "doesn't look up an empty city" do
    expect(described_class.new(" ").call).to be_nil
    expect(OpenMeteo).not_to have_received(:get_json)
  end
end
