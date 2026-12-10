require "rails_helper"

RSpec.describe SoilmateContext do
  let(:user) do
    create(:user, first_name: "Elena", food_preferences: "tomatoes, basil", weekly_minutes: 25,
                  care_style: "daily_ritual", household_adults: 2, household_kids: 1)
  end
  let(:space) do
    create(:space, user: user, name: "Berlin Balcony", kind: "balcony", city: "Berlin",
                   area_m2: 6, sun_hours_per_day: 6.5, orientation: "south")
  end

  subject(:prompt) { described_class.new(space, today: Date.new(2027, 4, 10)).to_prompt }

  it "describes the gardener" do
    expect(prompt).to include("Elena")
    expect(prompt).to include("tomatoes, basil")
    expect(prompt).to include("25 minutes a week")
    expect(prompt).not_to include("Household", "2 adults") # not asked any more
  end

  it "describes the space" do
    expect(prompt).to include("Berlin Balcony")
    expect(prompt).to include("balcony of 6 m² in Berlin")
    expect(prompt).to include("facing south")
    expect(prompt).to include("6.5 hours of direct sun")
  end

  it "includes today's date for the season" do
    expect(prompt).to include("10 April 2027")
  end

  it "describes the climate, so the AI knows the season where the gardener lives" do
    expect(prompt).to include("Climate: northern hemisphere, it is spring there now")

    space.update!(city: "Rio de Janeiro", latitude: -22.9)
    expect(described_class.new(space, today: Date.new(2027, 4, 10)).to_prompt).to include("tropical climate")
  end

  # The country (region) helps the AI think of crops people grow there
  it "names the country of the space" do
    space.update!(region: create(:region, code: "BR", name: "Brazil"))

    expect(prompt).to include("Country: Brazil (BR)")
  end

  it "says 'unknown' instead of leaving gaps when details are missing" do
    user.update!(food_preferences: nil, weekly_minutes: nil)
    space.update!(sun_hours_per_day: nil, orientation: nil)

    expect(prompt).to include("Likes to eat: unknown")
    expect(prompt).not_to include("facing")
  end

  describe "the set-up" do
    it "describes how the gardener grows, so the AI can fit the crops to it" do
      space.update!(growing_methods: %w[raised_bed], soil_depth: "deep", covered: true,
                    wind: "windy", water_access: "carry_water")

      expect(prompt).to include("Set-up: grows in a raised bed, deep soil (more than 40 cm), " \
                                "covered (rain doesn't reach the plants), a very windy spot, " \
                                "water has to be carried there.")
    end

    it "names every way the gardener grows" do
      space.update!(growing_methods: %w[pots raised_bed])

      expect(prompt).to include("Set-up: grows in pots and planters and a raised bed")
    end

    it "says the plants are indoors on a windowsill" do
      space.update!(kind: "windowsill")

      expect(prompt).to include("windowsill (indoors)")
    end

    it "leaves the set-up out when nothing is known" do
      expect(prompt).not_to include("Set-up:")
    end
  end

  # So the AI tells a balcony gardener to keep tray crops inside in winter
  it "says tray crops grow indoors when it's cold outside" do
    space = create(:space, kind: "balcony", latitude: 52.5)

    text = described_class.new(space, today: Date.new(2026, 12, 3)).to_prompt

    expect(text).to include("too cold outside", "indoors on a bright windowsill")
    expect(described_class.new(space, today: Date.new(2027, 6, 3)).to_prompt).not_to include("too cold outside")
  end

  # So the AI doesn't plan sowing for days the gardener is away
  it "says when the gardener is away" do
    space.user.update!(away_from: Date.new(2027, 7, 1), away_until: Date.new(2027, 7, 14))

    expect(prompt).to include("Away from 1 July to 14 July 2027")
  end
end
