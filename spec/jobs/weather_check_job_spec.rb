require "rails_helper"

RSpec.describe WeatherCheckJob do
  it "checks the weather for every space with an active plan" do
    with_plan = create(:plan).space
    create(:plan, status: "archived") # its space has no active plan
    create(:space)                    # no plan at all
    check = instance_double(WeatherCheck, call: [])
    allow(WeatherCheck).to receive(:new).and_return(check)

    described_class.perform_now

    expect(WeatherCheck).to have_received(:new).once.with(with_plan)
  end
end
