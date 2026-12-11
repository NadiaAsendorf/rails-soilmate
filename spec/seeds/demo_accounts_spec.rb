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

  # Elena gardens in the tropics (Bangkok), 3 months in: one plan of three crops that like the heat, some
  # already picked, the chillies nearly ready. Tatiana signs up live for Berlin.
  it "gives Elena 3 months on a Bangkok balcony: basil, chillies and cucumbers" do
    described_class.reset!
    elena = demo_user("elena")
    plan = elena.plans.active.sole

    expect(elena.spaces.sole).to have_attributes(city: "Bangkok", kind: "balcony")
    expect(elena.spaces.sole.region.code).to eq("TH")
    expect(plan.plantings.map { |planting| planting.crop.name })
      .to contain_exactly("Basil", "Chilli Pepper", "Snack Cucumber")
    expect(plan.plantings.map(&:crop).map(&:max_temp_c)).to all(be >= 35) # Bangkok's heat
    expect(elena.plans.archived).to be_empty
    expect(elena.created_at.to_date).to be <= 90.days.ago.to_date
    expect(Harvest.for_plans(elena.plans).count).to be > 5
    expect(plan.tasks.where(due_on: Date.today).where.not(kind: "weather_alert")).to exist
  end

  # Local crops the AI added are part of the demo, but already approved: the review isn't shown
  it "adds local crops the AI suggested, already approved: lemongrass in Thailand, Malabar spinach in Colombia" do
    create(:crop, name: "Malabar Spinach", source: "ai", status: "pending") # left from an earlier reset on Heroku

    described_class.reset!

    lemongrass = Crop.find_by!(name: "Lemongrass")
    expect(lemongrass).to have_attributes(source: "ai", status: "approved", suggested_by: demo_user("elena"))
    expect(lemongrass.regions.pluck(:code)).to include("TH")
    expect(Crop.find_by!(name: "Malabar Spinach")).to have_attributes(status: "approved",
                                                                      suggested_by: demo_user("maria"))
    expect(Crop.where(name: "Kohlrabi")).to be_empty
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
