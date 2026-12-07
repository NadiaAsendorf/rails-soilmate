require "rails_helper"

RSpec.describe WeatherAlerts do
  let(:today) { Date.new(2027, 4, 10) }
  let(:space) { create(:space) }
  let(:plan) { create(:plan, space: space) }
  let(:basil) { create(:crop, name: "Basil", min_temp_c: 10, max_temp_c: 35) }
  let(:tomato) { create(:crop, name: "Cherry Tomato", min_temp_c: 10, max_temp_c: 35) }
  let(:lettuce) { create(:crop, name: "Lettuce", min_temp_c: 0, max_temp_c: 26) }

  before do
    [basil, tomato, lettuce].each { |crop| create(:planting, plan: plan, crop: crop) }
  end

  def forecast(min: 12, max: 22, rain: 0, wind: 10)
    { date: today + 1, min_temp_c: min, max_temp_c: max, rain_mm: rain, wind_kmh: wind }
  end

  def alerts_for(weather)
    described_class.new(space, weather, today: today).call
  end

  it "creates nothing on a mild day" do
    expect(alerts_for(forecast)).to be_empty
    expect(plan.tasks.weather_alert).to be_empty
  end

  describe "cold night" do
    it "warns tonight about the crops that can't take it, with steps" do
      alert = alerts_for(forecast(min: 4)).first

      expect(alert).to have_attributes(kind: "weather_alert", priority: "important",
                                       due_on: today, time_of_day: "evening",
                                       title: "Cold night ahead (4 °C): protect your basil and cherry tomato")
      expect(alert.guide_steps.pluck(:title)).to include("Bring pots inside or against the wall")
    end

    it "leaves out a crop that died" do
      plan.plantings.find_by(crop: tomato).update!(status: "died")

      expect(alerts_for(forecast(min: 4)).first.title).to eq("Cold night ahead (4 °C): protect your basil")
    end
  end

  it "warns about a hot day for the crops that dislike heat" do
    alert = alerts_for(forecast(max: 31)).first

    expect(alert.title).to eq("Hot day tomorrow (31 °C): keep your lettuce cool")
    expect(alert.due_on).to eq(today + 1)
  end

  it "warns about strong wind and heavy rain" do
    titles = alerts_for(forecast(wind: 62, rain: 18)).map(&:title)

    expect(titles).to contain_exactly("Strong wind tomorrow (62 km/h): secure your plants",
                                      "Heavy rain tomorrow (18 mm): you may not need to water")
  end

  it "doesn't add the same alert twice when the check runs again" do
    alerts_for(forecast(min: 4))

    expect { alerts_for(forecast(min: 3)) }.not_to change(Task, :count)
  end

  it "leaves out windowsill crops (no planting window): they grow indoors" do
    microgreens = create(:crop, name: "Microgreens", min_temp_c: 10, sow_from_month: nil, sow_to_month: nil)
    plan.plantings.update_all(stage: "done")
    create(:planting, plan: plan, crop: microgreens)

    expect(alerts_for(forecast(min: 2))).to be_empty
  end

  it "compares the rounded temperature, the one people see" do
    expect(alerts_for(forecast(max: 26.4))).to be_empty # lettuce copes up to 26 °C
    expect(alerts_for(forecast(max: 26.6)).map(&:title)).to eq(["Hot day tomorrow (27 °C): keep your lettuce cool"])
  end

  it "ignores crops that are finished" do
    plan.plantings.where(crop: [basil, tomato]).update_all(stage: "done")

    expect(alerts_for(forecast(min: 4))).to be_empty
  end

  it "does nothing without an active plan or a forecast" do
    plan.archived!

    expect(alerts_for(forecast(min: -5))).to be_empty
    expect(described_class.new(space, nil, today: today).call).to be_empty
  end

  describe "the space's set-up" do
    it "creates nothing for a windowsill: the plants are indoors" do
      space.update!(kind: "windowsill")

      expect(alerts_for(forecast(min: -2, wind: 70, rain: 30))).to be_empty
    end

    it "skips the heavy rain alert when the rain doesn't reach the plants" do
      space.update!(covered: true)

      expect(alerts_for(forecast(rain: 30))).to be_empty
    end

    it "warns about wind sooner on a very windy spot (high floor, rooftop)" do
      expect(alerts_for(forecast(wind: 40))).to be_empty

      space.update!(wind: "windy")
      expect(alerts_for(forecast(wind: 40)).map(&:title)).to include(a_string_starting_with("Strong wind"))
    end
  end
end
