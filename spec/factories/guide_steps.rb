FactoryBot.define do
  factory :guide_step do
    task
    sequence(:position) { |n| n }
    title { "Prepare the water" }
    body { "Fill your bottle with room temperature water." }
  end
end
