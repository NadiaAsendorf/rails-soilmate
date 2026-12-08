FactoryBot.define do
  factory :region do
    # Region codes are two unique letters: AA, AB, AC... (676 before they repeat)
    sequence(:code) { |n| [(65 + ((n / 26) % 26)).chr, (65 + (n % 26)).chr].join }
    name { "Testland" }
  end
end
