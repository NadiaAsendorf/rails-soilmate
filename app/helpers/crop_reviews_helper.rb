# The review dialog for admins (components/crop_review): the crops the AI added, as plain values.
module CropReviewsHelper
  # [{ id:, name:, photo:, meta: "Suggested by Ana · Leafy", facts: [fact list rows], tips: [...] }, ...]
  def crop_review_items(crops)
    crops.map do |crop|
      { id: crop.id, name: crop.name, photo: crop_photo(crop), meta: review_meta(crop),
        facts: region_facts(crop) + crop_facts(crop), tips: local_tips(crop) }
    end
  end

  private

  # How it grows in each region, alphabetical by country (Brazil, India...)
  def local_growing(crop)
    crop.crop_regions.sort_by { |local| local.region.name }
  end

  # "Suggested by Ana · Leafy"
  def review_meta(crop)
    ["Suggested by #{crop.suggested_by&.first_name || 'Soilmate'}", crop.category&.capitalize].compact.join(" · ")
  end

  # "Brazil: Sow when the rains start." for each region with a tip
  def local_tips(crop)
    with_tip = local_growing(crop).select { |local| local.local_tip.present? }
    with_tip.map { |local| "#{local.region.name}: #{local.local_tip}" }
  end

  # When to plant it in each region where it was suggested: "Sep–Nov", or "Any time"
  def region_facts(crop)
    local_growing(crop).map do |local|
      months = [local.sow_from_month, local.sow_to_month]
      value = months.all? ? months.map { |month| Date::ABBR_MONTHNAMES[month] }.join("–") : "Any time"
      { icon: :calendar, label: "Plant in #{local.region.name} (#{local.region.code})", value: value }
    end
  end

  # The numbers the plans and the impact maths will use, so the admin can spot a silly one
  def crop_facts(crop)
    [
      { icon: :clock, label: "First harvest", value: "#{crop.days_to_harvest} days" },
      { icon: :sun, label: "Sun", value: "#{crop.sun_hours_min.to_f.to_s.delete_suffix('.0')} h a day" },
      { icon: :ruler, label: "Spacing", value: "#{crop.spacing_cm} cm" },
      { icon: :coin, label: "Price", value: "#{cents_as_euros(crop.price_cents_per_kg)} / kg" }
    ]
  end
end
