# Friendly labels for the space's choices, used by the space form and the onboarding chips.
#
#   space_choices(:soil_depth) # => [["Shallow (less than 20 cm)", "shallow"], ...]
module SpacesHelper
  SPACE_CHOICE_LABELS = {
    kind: { "windowsill" => "Windowsill (indoors)", "balcony" => "Balcony", "terrace" => "Terrace or rooftop",
            "garden" => "Garden", "allotment" => "Allotment / shared garden" },
    growing_method: { "pots" => "Pots & planters", "railing_boxes" => "Railing boxes", "grow_bags" => "Grow bags",
                      "raised_bed" => "Raised bed", "in_ground" => "In the ground", "vertical" => "Vertical / wall" },
    soil_depth: { "shallow" => "Shallow (less than 20 cm)", "medium" => "Medium (20 to 40 cm)",
                  "deep" => "Deep (more than 40 cm)" },
    wind: { "sheltered" => "Sheltered", "some_wind" => "Some wind", "windy" => "Very windy" },
    water_access: { "tap_nearby" => "Tap or hose nearby", "carry_water" => "I carry water" }
  }.freeze

  # [label, value] pairs for components/choice_chips. not_sure: true adds a "Not sure" chip (saves nil).
  def space_choices(attribute, not_sure: false)
    choices = SPACE_CHOICE_LABELS.fetch(attribute).map { |value, label| [label, value] }
    not_sure ? choices + [["Not sure", ""]] : choices
  end

  # "Raised bed", for showing a saved choice
  def space_choice_label(attribute, value)
    SPACE_CHOICE_LABELS.fetch(attribute)[value]
  end

  # "Pots & planters, Raised bed", or nil when none is chosen
  def growing_methods_label(methods)
    methods.map { |method| space_choice_label(:growing_method, method) }.join(", ").presence
  end

  # The layout picture's blocks (GardenLayout) with what components/garden_layout shows for each crop:
  # its photo, its page, its stage and how far it has grown (crops: SpaceOverview's crops). Free stays plain.
  def garden_layout_blocks(layout, crops)
    by_id = crops.index_by { |crop| crop[:planting].id }
    layout[:blocks].map do |block|
      crop = by_id[block[:planting_id]]
      next block if block[:free] || crop.nil?

      planting = crop[:planting]
      block.merge(photo: crop_photo(planting.crop), path: planting_path(planting),
                  stage_text: planting_badge(planting).first, percent: crop[:percent])
    end
  end

  # Everything components/garden_layout needs for one of My Space's cards (MySpaceOverview summary)
  def garden_layout_locals(summary)
    layout = summary[:layout]
    { layout: layout.merge(blocks: garden_layout_blocks(layout, summary[:overview][:crops])),
      id: "garden-#{summary[:space].id}", title: summary[:space].name }
  end
end
