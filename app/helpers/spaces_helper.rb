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

  # The set-up in a few words: "Raised bed · Deep soil · Very windy" (only what the user told us)
  def space_set_up(space)
    [space_choice_label(:growing_method, space.growing_method),
     ("#{space.soil_depth.humanize} soil" if space.soil_depth),
     ("Covered from rain" if space.covered),
     (space_choice_label(:wind, space.wind) if space.windy?)].compact.join(" · ")
  end

  # "Raised bed", for showing a saved choice
  def space_choice_label(attribute, value)
    SPACE_CHOICE_LABELS.fetch(attribute)[value]
  end
end
