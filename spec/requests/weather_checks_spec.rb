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

  # The button at the top of My Space checks every space that has an active plan
  it "checks all my spaces with a plan at once" do
    create(:plan, space: space)
    rooftop = create(:space, user: user, name: "Rooftop")
    create(:plan, space: rooftop)
    create(:space, user: user, name: "No plan yet")
    create(:plan, space: create(:space)) # someone else's
    allow(WeatherCheck).to receive(:new).and_return(instance_double(WeatherCheck, call: [build(:task)]))

    post weather_check_path

    expect(WeatherCheck).to have_received(:new).twice
    expect(flash[:notice]).to eq("Soilmate checked the forecast: 2 weather alerts added.")
  end

  it "does not check someone else's space" do
    post space_weather_check_path(create(:space))

    expect(response).to redirect_to(root_path)
  end

  # Weather alerts are notifications (the bell's panel), not part of Today's care list
  it "shows weather alerts in the notifications, labelled as weather" do
    plan = create(:plan, space: space)
    create(:task, plan: plan, kind: "weather_alert", priority: "important", due_on: Date.today,
                  title: "Cold night ahead (2 °C): protect your basil")

    get notifications_path

    expect(response.body).to include("Cold night ahead (2 °C): protect your basil", "#{space.city} weather")
  end
end
