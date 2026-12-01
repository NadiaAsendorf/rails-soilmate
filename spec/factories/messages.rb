FactoryBot.define do
  factory :message do
    chat
    role { "user" }
    content { "My tomato leaves are turning yellow. What should I do?" }
  end
end
