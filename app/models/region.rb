# A region is a country, named by its ISO code ("BR", "DE", "JP").
# It's created the first time a space in that country appears (Region.for_code), so Soilmate
# works anywhere in the world without a fixed list. Crops the AI adds are tied to regions
# (CropRegion: local planting months), so they're only suggested where they grow.
class Region < ApplicationRecord
  has_many :spaces, dependent: :nullify
  has_many :crop_regions, dependent: :destroy

  validates :code, presence: true, uniqueness: true, format: { with: /\A[A-Z]{2}\z/ }
  validates :name, presence: true

  # Region.for_code("br", name: "Brazil") # => the Brazil region (created if it's the first time)
  def self.for_code(code, name:)
    return nil if code.blank?

    find_or_create_by!(code: code.to_s.upcase) { |region| region.name = name.presence || code.to_s.upcase }
  end
end
