FactoryBot.define do
  factory :plan do
    space
    title { "Spring Cycle" }
    summary { "Tomatoes and herbs on the balcony" }
    starts_on { Date.today }
  end
end
