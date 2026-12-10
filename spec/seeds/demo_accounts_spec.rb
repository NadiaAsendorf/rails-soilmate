require "rails_helper"
require Rails.root.join("db/seeds/demo_accounts")

# The demo accounts can be loaded on Heroku (bin/rails demo:reset) without touching anyone else:
# only elena@ and maria@gmail.com are replaced, and tatiana@gmail.com (signed up live in the demo) is deleted
# so the live sign-up works again. The old demo accounts (…@soilmate.com) go too.
RSpec.describe DemoAccounts do
  let!(:someone) { create(:user, email: "real.gardener@example.com") }
  let!(:their_plan) { create(:plan, space: create(:space, user: someone)) }

  def demo_user(name)
    User.find_by!(email: "#{name}@gmail.com")
  end

  it "creates Elena and Maria with short emails and the demo password" do
    described_class.reset!

    expect(User.where(email: %w[elena@gmail.com maria@gmail.com]).count).to eq(2)
    expect(demo_user("maria").valid_password?("Soilmate123!")).to be(true)
  end

  # Tatiana signs up live during the demo: each reset frees her email again
  it "deletes the live demo account, and the old demo accounts" do
    create(:user, email: "tatiana@gmail.com")
    create(:user, email: "bruno@soilmate.com")

    described_class.reset!

    expect(User.where(email: %w[tatiana@gmail.com bruno@soilmate.com])).to be_empty
  end

  it "gives Maria a year in Barichara: two spaces, past seasons and plenty of harvests" do
    described_class.reset!
    maria = demo_user("maria")

    expect(maria.spaces.pluck(:city).uniq).to eq(["Barichara"])
    expect(maria.spaces.count).to eq(2)
    expect(maria.plans.archived.count).to be >= 2
    expect(maria.plans.active.count).to eq(2)
    expect(Harvest.for_plans(maria.plans).sum(:weight_g)).to be > 20_000
    expect(maria.created_at).to be < 360.days.ago
  end

  it "gives Elena 3 months on her Berlin balcony, with an earlier season" do
    described_class.reset!
    elena = demo_user("elena")

    expect(elena.created_at.to_date).to be <= 90.days.ago.to_date
    expect(elena.plans.archived.count).to eq(1)
    expect(elena.plans.active.count).to eq(1)
  end

  # On Heroku people have used the demo accounts: their chats about plans and crops go with them
  it "replaces demo accounts that have planning chats and crop questions" do
    described_class.reset!
    elena = demo_user("elena")
    plan = elena.plans.active.first
    create(:chat, user: elena, kind: "planning", space: plan.space, plan: plan)
    create(:chat, user: elena, kind: "question", planting: plan.plantings.first)

    expect { described_class.reset! }.not_to raise_error
    expect(demo_user("elena").chats).to be_empty
  end

  it "can run again: replaces the demo accounts, the same every time, and leaves everyone else alone" do
    described_class.reset!
    first = Harvest.for_plans(demo_user("maria").plans).pluck(:weight_g).sort
    described_class.reset!

    expect(User.where(email: DemoAccounts::EMAILS).count).to eq(2)
    expect(Harvest.for_plans(demo_user("maria").plans).pluck(:weight_g).sort).to eq(first)
    expect(someone.reload).to be_present
    expect(their_plan.reload).to be_active
  end
end
