FactoryBot.define do
  factory :task do
    plan
    title { "Foliar spraying" }
    description { "Mist the leaves gently" }
    due_on { Date.today }
    time_of_day { "morning" }
    duration_min { 10 }
  end
end
