require "rails_helper"

RSpec.describe "Weather check", type: :request do
  let(:user) { create(:user) }
  let(:space) { create(:space, user: user) }

  before { sign_in user }

  it "checks the weather now and shows the result on Today" do
    allow(WeatherCheck).to receive(:new).with(space)
                                        .and_return(instance_double(WeatherCheck, call: [build(:task)]))

    post space_weather_check_path(space)

    expect(response).to redirect_to(today_path)
    expect(flash[:notice]).to eq("Soilmate checked the forecast: 1 weather alert added.")
  end

  it "says when there is nothing to worry about" do
    allow(WeatherCheck).to receive(:new).and_return(instance_double(WeatherCheck, call: []))

    post space_weather_check_path(space)

    expect(flash[:notice]).to eq("Soilmate checked the forecast: no weather worries for your plants.")
  end

  it "does not check someone else's space" do
    post space_weather_check_path(create(:space))

    expect(response).to redirect_to(root_path)
  end

  it "shows weather alerts on Today with their own badge" do
    plan = create(:plan, space: space)
    create(:task, plan: plan, kind: "weather_alert", priority: "important", due_on: Date.today,
                  title: "Cold night ahead (2 °C): protect your basil")

    get today_path

    expect(response.body).to include("Cold night ahead (2 °C): protect your basil", "Weather alert")
  end
end
