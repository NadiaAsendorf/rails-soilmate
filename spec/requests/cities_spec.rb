require "rails_helper"

# GET /cities?q=...: the city suggestions shown under the City field
RSpec.describe "Cities", type: :request do
  let(:lisbon) do
    { label: "Lisbon, Lisbon District, Portugal", city: "Lisbon, Portugal", latitude: 38.7, longitude: -9.1 }
  end

  it "returns the matching cities as JSON" do
    sign_in create(:user)
    allow(CitySearch).to receive(:new).with("Lisb").and_return(instance_double(CitySearch, call: [lisbon]))

    get cities_path(q: "Lisb")

    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.first["city"]).to eq("Lisbon, Portugal")
  end

  it "is only for signed-in users" do
    get cities_path(q: "Lisb")

    expect(response).to redirect_to(new_user_session_path)
  end
end
