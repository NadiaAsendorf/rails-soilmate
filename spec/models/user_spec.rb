require "rails_helper"

RSpec.describe User, type: :model do
  it "has a valid factory" do
    expect(build(:user)).to be_valid
  end

  describe "associations" do
    it { should have_many(:spaces).dependent(:destroy) }
    it { should have_many(:plans).through(:spaces) }
    it { should have_many(:chats).dependent(:destroy) }
  end

  # Admins review the crops the AI adds (Crop status "pending")
  it "is not an admin unless set on purpose" do
    expect(build(:user).admin?).to be(false)
  end

  describe "enums" do
    it do
      should define_enum_for(:care_style)
        .with_values(daily_ritual: "daily_ritual", weekend_batch: "weekend_batch")
        .backed_by_column_of_type(:string)
        .validating(allowing_nil: true)
    end
  end

  describe "validations" do
    it { should validate_numericality_of(:weekly_minutes).only_integer.is_greater_than(0).allow_nil }
    it { should validate_numericality_of(:household_adults).only_integer.is_greater_than_or_equal_to(0).allow_nil }
    it { should validate_numericality_of(:household_kids).only_integer.is_greater_than_or_equal_to(0).allow_nil }
  end

  # Secure passwords: 8+ characters with a lowercase and an uppercase letter, a number and a symbol
  describe "password rules" do
    it "accepts a password that follows all the rules" do
      expect(build(:user, password: "Soilmate123!")).to be_valid
    end

    {
      "Sh0rt!" => "at least 8 characters",
      "SOILMATE123!" => "one lowercase letter",
      "soilmate123!" => "one uppercase letter",
      "Soilmate!!!" => "one number",
      "Soilmate123" => "one symbol (e.g. ! ? @ #)"
    }.each do |password, missing_rule|
      it "rejects #{password.inspect} because it needs #{missing_rule}" do
        user = build(:user, password: password)

        expect(user).not_to be_valid
        expect(user.errors[:password].join).to include(missing_rule)
      end
    end

    # Saving other fields doesn't ask for the password again
    it "doesn't check the password when it isn't being changed" do
      user = create(:user)

      expect(User.find(user.id).update(first_name: "Bia")).to be(true)
    end
  end

  # food_preferences is saved as text ("tomatoes, basil"); the onboarding tags read and write it as a list
  describe "#food_tags" do
    it "splits the food preferences into a list" do
      user = build(:user, food_preferences: "tomatoes, basil")

      expect(user.food_tags).to eq(["tomatoes", "basil"])
    end

    it "is empty when there are no food preferences" do
      expect(build(:user, food_preferences: nil).food_tags).to eq([])
    end
  end

  describe "#food_tags=" do
    it "joins the chosen tags into the food preferences text, ignoring blanks" do
      user = build(:user)

      user.food_tags = ["", "tomatoes", "herbs"]

      expect(user.food_preferences).to eq("tomatoes, herbs")
    end
  end

  describe "#plans" do
    it "returns the plans of all the user's spaces" do
      user = create(:user)
      balcony_plan = create(:plan, space: create(:space, user: user))
      garden_plan = create(:plan, space: create(:space, user: user, kind: "garden"))
      create(:plan) # belongs to someone else

      expect(user.plans).to contain_exactly(balcony_plan, garden_plan)
    end
  end

  # Onboarding tags ("tomatoes", "salads", "herbs") matched to catalog crops
  describe "#likes?" do
    it "matches a food tag to the crops it means" do
      user = build(:user, food_preferences: "tomatoes, salads, herbs")

      expect(user.likes?(build(:crop, name: "Cherry Tomato"))).to be(true)
      expect(user.likes?(build(:crop, name: "Rocket", category: "leafy"))).to be(true)
      expect(user.likes?(build(:crop, name: "Basil", category: "herb"))).to be(true)
      expect(user.likes?(build(:crop, name: "Carrot", category: "veg"))).to be(false)
    end

    it "also understands free text, e.g. from an older profile" do
      expect(build(:user, food_preferences: "kale").likes?(build(:crop, name: "Kale"))).to be(true)
    end
  end

  # Profile: food is picked from the crop catalog, plus anything else in a text field
  describe "liked crops and other food" do
    it "means exactly the crop that was picked" do
      user = build(:user, food_preferences: "Sweet Pepper")

      expect(user.likes?(build(:crop, name: "Sweet Pepper"))).to be(true)
      expect(user.likes?(build(:crop, name: "Chilli Pepper"))).to be(false)
    end

    it "saves the picked crops and the other food together" do
      user = create(:user)

      user.update!(liked_crops: ["Basil", "Cherry Tomato", ""], other_food: " pumpkins ")

      expect(user.food_preferences).to eq("Basil, Cherry Tomato, pumpkins")
    end

    it "keeps what isn't a crop or an onboarding tag as other food" do
      expect(build(:user, food_preferences: "tomatoes, Basil, pumpkins").other_food).to eq("pumpkins")
    end
  end

  # Away mode: travelling from away_from to away_until, both days included
  describe "away dates" do
    let(:user) { build(:user, away_from: Date.new(2027, 7, 1), away_until: Date.new(2027, 7, 14)) }

    it "is away on every day of the trip, and not before or after" do
      expect(user.away_on?(Date.new(2027, 7, 1))).to be(true)
      expect(user.away_on?(Date.new(2027, 7, 14))).to be(true)
      expect(user.away_on?(Date.new(2027, 6, 30))).to be(false)
      expect(user.away_on?(Date.new(2027, 7, 15))).to be(false)
      expect(user.away_dates).to eq(Date.new(2027, 7, 1)..Date.new(2027, 7, 14))
    end

    it "is never away without dates" do
      expect(build(:user).away_on?(Date.today)).to be(false)
      expect(build(:user).away_dates).to be_nil
    end

    it "needs both dates, and the return after leaving" do
      expect(build(:user, away_from: Date.today)).not_to be_valid
      expect(build(:user, away_from: Date.today, away_until: Date.yesterday)).not_to be_valid
    end
  end
end
