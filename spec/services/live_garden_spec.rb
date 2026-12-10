require "rails_helper"

RSpec.describe LiveGarden do
  let(:today) { Date.new(2026, 5, 20) }
  let(:space) { create(:space, length_m: 2.5, width_m: 1.6) }
  let(:plan) { create(:plan, space: space) }

  def plant(name, sun_hours_min: nil, **attributes)
    create(:planting, plan: plan, crop: create(:crop, name: name, **{ sun_hours_min: }.compact), area_m2: 0.5,
                      planted_on: today - 10, expected_harvest_on: today + 30,
                      stage: "growing", stage_chosen: true, **attributes)
  end

  # The crops as SpaceOverview gives them (planting, growth % and days left)
  def garden
    crops = SpaceOverview.new(space, plan, today: today).call[:crops]
    described_class.new(space, plan, crops: crops, today: today).call
  end

  it "draws a planter seen from the side for a few crops" do
    LiveGarden::PLANTER_MAX_CROPS.times { |index| plant("Crop #{index}") }

    expect(garden[:view]).to eq(:planter)
    expect(garden[:planter][:slots].size).to eq(LiveGarden::PLANTER_MAX_CROPS)
  end

  it "draws the whole space as a little 3D balcony from one crop more" do
    (LiveGarden::PLANTER_MAX_CROPS + 1).times { |index| plant("Crop #{index}") }

    expect(garden[:view]).to eq(:balcony)
    expect(garden[:balcony][:boxes].size).to eq(LiveGarden::PLANTER_MAX_CROPS + 1)
    # Phones always show the planter (the 3D balcony is too small there)
    expect(garden[:planter][:slots].size).to eq(LiveGarden::PLANTER_MAX_CROPS + 1)
  end

  it "draws an empty planter without a plan or crops" do
    expect(described_class.new(space, nil, crops: [], today: today).call).to include(view: :empty, crops: [])
  end

  # The sun warning that used to sit in the space's details: crops wanting more sun than the space gets
  it "flags the crops that want more sun than the space gets" do
    space.update!(sun_hours_per_day: 3)
    plant("Tomato", sun_hours_min: 6)
    plant("Mint", sun_hours_min: 2)

    expect(garden[:low_sun]).to be(true)
    expect(garden[:crops].to_h { |crop| [crop[:name], crop[:low_sun]] }).to eq("Tomato" => true, "Mint" => false)
  end

  it "doesn't warn about the sun when the space's sun hours aren't known" do
    space.update!(sun_hours_per_day: nil)
    plant("Tomato", sun_hours_min: 6)

    expect(garden[:low_sun]).to be(false)
  end

  # How deep the planter's soil is drawn: the space's soil depth, or else what the plants grow in
  it "draws the soil from the space's soil depth" do
    space.update!(soil_depth: "deep", growing_methods: %w[railing_boxes])

    expect(garden[:soil]).to eq(:deep)
  end

  it "guesses the soil from what the plants grow in when the depth isn't known" do
    space.update!(soil_depth: nil, growing_methods: %w[railing_boxes])
    expect(garden[:soil]).to eq(:shallow)

    space.update!(growing_methods: %w[pots raised_bed])
    expect(garden[:soil]).to eq(:deep)

    space.update!(growing_methods: %w[pots])
    expect(garden[:soil]).to eq(:medium)
  end

  # Right after a harvest: no more "Pick me!" and the fruit shows as picked, until it's ready again
  it "shows a crop as picked, not ready, for a few days after its harvest" do
    basil = plant("Basil", stage: "harvesting", stage_chosen: true)
    create(:harvest, planting: basil, harvested_on: today - 1)

    expect(garden[:crops].first).to include(ready: false, picked: true)
    expect(garden[:ready_count]).to eq(0)
  end

  it "is ready to pick again once the regrowing days have passed" do
    basil = plant("Basil", stage: "harvesting", stage_chosen: true)
    create(:harvest, planting: basil, harvested_on: today - LiveGarden::REGROW_DAYS)

    expect(garden[:crops].first).to include(ready: true, picked: false)
  end

  # Finished after its harvest (stage done): it leaves the planter, and its part is free soil again
  it "leaves a finished crop out, giving its room back" do
    plant("Basil")
    radish = plant("Radish")
    with_radish = garden[:planter][:free]
    radish.update!(stage: "done")

    expect(garden[:crops].map { |crop| crop[:name] }).to eq(["Basil"])
    expect(garden[:planter][:free][:width]).to be > with_radish[:width]
  end

  it "uses the space's real length and width" do
    expect(garden).to include(length_m: 2.5, width_m: 1.6)
  end

  it "leaves out finished and dead crops" do
    plant("Basil")
    plant("Kale", stage: "done")
    plant("Chard", health: "died")

    expect(garden[:crops].map { |crop| crop[:name] }).to eq(["Basil"])
  end

  it "knows which crops are seedlings and which are ready to pick" do
    plant("Basil", stage: "harvesting", stage_chosen: true)
    plant("Rocket", stage: "seedling", stage_chosen: true)

    crops = garden[:crops].index_by { |crop| crop[:name] }
    expect(crops["Basil"]).to include(ready: true, seedling: false)
    expect(crops["Rocket"]).to include(ready: false, seedling: true)
    expect(garden[:ready_count]).to eq(1)
  end

  it "points at a crop's oldest missed task, so its plant can show a warning" do
    basil = plant("Basil")
    old = create(:task, plan: plan, planting: basil, due_on: today - 3)
    create(:task, plan: plan, planting: basil, due_on: today - 1)
    create(:task, plan: plan, planting: basil, due_on: today - 4, status: "done")

    expect(garden[:crops].first[:overdue_task]).to eq(old)
  end

  it "doesn't warn about a watering from yesterday (it only mattered on its day)" do
    basil = plant("Basil")
    create(:task, plan: plan, planting: basil, due_on: today - 1, kind: "watering")

    expect(garden[:crops].first[:overdue_task]).to be_nil
  end

  describe "the sky" do
    before { plant("Basil") }

    # The same WeatherNow answer as the weather pill in the top bar
    def weather(icon:, day: true, rain_chance: 0, condition: "Cloudy", code: nil)
      answer = { icon: icon, day: day, rain_chance: rain_chance, condition: condition, code: code }
      allow(WeatherNow).to receive(:new).with(latitude: space.latitude, longitude: space.longitude)
                                        .and_return(instance_double(WeatherNow, call: answer))
    end

    it "follows the weather there right now" do
      { sun: :sun, cloud_sun: :partly, cloud: :cloud, fog: :cloud, rain: :rain, storm: :storm, snow: :snow }
        .each do |icon, sky|
          weather(icon: icon)
          expect(garden[:sky]).to eq(sky)
        end
    end

    it "rains when the chance of rain is high enough, even under plain clouds" do
      weather(icon: :cloud, rain_chance: LiveGarden::RAIN_CHANCE_PERCENT)
      expect(garden[:sky]).to eq(:rain)

      weather(icon: :cloud, rain_chance: LiveGarden::RAIN_CHANCE_PERCENT - 1)
      expect(garden[:sky]).to eq(:cloud)
    end

    it "tells drizzle and a downpour apart from ordinary rain" do
      weather(icon: :rain, condition: "Drizzle", code: 53)
      expect(garden[:sky]).to eq(:drizzle)

      weather(icon: :rain, condition: "Rain", code: 65)
      expect(garden[:sky]).to eq(:storm)
    end

    it "still rains at night" do
      weather(icon: :rain, day: false)

      expect(garden).to include(sky: :rain, night: true)
    end

    it "is a night sky once it's dark there" do
      weather(icon: :sun, day: false)

      expect(garden).to include(sky: :sun, night: true)
    end

    # Open-Meteo is blocked in specs, like when it can't be reached
    it "is a plain sunny day when there is no weather" do
      expect(garden).to include(sky: :sun, night: false)
    end
  end
end
