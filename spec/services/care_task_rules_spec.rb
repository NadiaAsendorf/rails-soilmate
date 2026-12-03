require "rails_helper"

RSpec.describe CareTaskRules do
  let(:today) { Date.new(2027, 4, 10) }

  # Buying supplies and sowing are StartTasks; the rules only plan the care after that
  it "doesn't sow, it waters and looks after the crop" do
    basil = create(:crop, name: "Basil", spacing_cm: 20, start_with: "seeds", seeds_per_packet: 300)

    titles = described_class.new(create(:planting, crop: basil, planted_on: today), today: today).call
                            .map { |task| task[:title] }

    expect(titles).to include("Water the basil")
    expect(titles.grep(/Sow/)).to be_empty
  end
end
