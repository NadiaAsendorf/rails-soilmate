# The whole crop catalog for the crop picker in a planning chat, grouped like a seed shop
# (Crop::GROUPS). Each crop says whether it fits this space now and, if not, why
# (CropFinder#reason_against), and whether the gardener said they like it.
#
#   CropChoices.new(space).call
#   # => [{ label: "Salads & leaves", crops: [{ crop: lettuce, reason: nil, liked: true },
#   #                                         { crop: kale, reason: "plant Mar–Aug", liked: false }] }, ...]
#
# Groups without crops are left out. Within a group the crops that fit come first.
class CropChoices
  def initialize(space, today: Date.today)
    @space = space
    @finder = CropFinder.new(space, today: today)
  end

  def call
    labels = Crop::GROUPS.keys + ["Other"]
    groups = offered_crops.group_by(&:group).sort_by { |label, _crops| labels.index(label) }
    groups.map do |label, crops|
      choices = crops.map { |crop| choice(crop) }
      { label: label, crops: choices.sort_by { |item| [item[:reason] ? 1 : 0, item[:crop].name] } }
    end
  end

  private

  # The catalog, plus crops the AI added for this region (Crop.offered_for)
  def offered_crops
    Crop.offered_for(@space).includes(:crop_regions)
  end

  def choice(crop)
    { crop: crop, reason: @finder.reason_against(crop), liked: @space.user.likes?(crop) }
  end
end
