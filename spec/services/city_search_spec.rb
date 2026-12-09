require "rails_helper"

RSpec.describe CitySearch do
  # A short version of what Open-Meteo's geocoding API sends back
  let(:api_body) do
    {
      results: [
        { name: "Lisbon", admin1: "Lisbon District", country: "Portugal", country_code: "PT", latitude: 38.72509,
          longitude: -9.1498 },
        { name: "Lisbon", admin1: "Ohio", country: "United States", latitude: 40.772, longitude: -80.76813 }
      ]
    }.to_json
  end

  # Never call the real API in specs: pretend it answered with api_body
  def stub_api(body:, success: true)
    response = instance_double(Net::HTTPResponse, body: body, is_a?: success)
    allow(Net::HTTP).to receive(:get_response).and_return(response)
  end

  it "returns each city with its state, country (name and code) and coordinates" do
    stub_api(body: api_body)

    expect(described_class.new("Lisb").call.first).to eq(
      label: "Lisbon, Lisbon District, Portugal",
      city: "Lisbon, Portugal",
      latitude: 38.72509,
      longitude: -9.1498,
      country_code: "PT",
      country_name: "Portugal"
    )
  end

  it "returns nothing for less than 2 letters, without calling the API" do
    allow(Net::HTTP).to receive(:get_response)

    expect(described_class.new("L").call).to eq([])
    expect(Net::HTTP).not_to have_received(:get_response)
  end

  it "returns nothing when no city matches" do
    stub_api(body: "{}")

    expect(described_class.new("Xyzxyz").call).to eq([])
  end

  it "returns nothing when the API is down" do
    allow(Net::HTTP).to receive(:get_response).and_raise(SocketError)

    expect(described_class.new("Lisb").call).to eq([])
  end
end
