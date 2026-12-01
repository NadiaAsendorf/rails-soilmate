FactoryBot.define do
  factory :harvest do
    planting
    harvested_on { Date.today }
    weight_g { 320 }
    note { "For pasta pomodoro" }
  end
end
