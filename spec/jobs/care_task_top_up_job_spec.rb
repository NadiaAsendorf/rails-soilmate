require "rails_helper"

RSpec.describe CareTaskTopUpJob do
  it "tops up the care of every active plan, not archived ones" do
    active = create(:plan, status: "active")
    archived = create(:plan, status: "archived")
    top_up = instance_double(CareTaskTopUp, call: nil)
    allow(CareTaskTopUp).to receive(:new).and_return(top_up)

    described_class.perform_now

    expect(CareTaskTopUp).to have_received(:new).with(active)
    expect(CareTaskTopUp).not_to have_received(:new).with(archived)
  end
end
