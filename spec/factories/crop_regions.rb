FactoryBot.define do
  factory :crop_region do
    crop
    region
    sow_from_month { 3 }
    sow_to_month { 9 }
    days_to_harvest { 70 }
    local_tip { "Sow after the rainy season." }
  end
end
