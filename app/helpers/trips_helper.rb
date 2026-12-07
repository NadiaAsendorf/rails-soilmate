# Away mode on the Profile page: TripPrep's crops and tips as fact_list / guide_list items.
module TripsHelper
  TRIP_VERDICTS = {
    fine: { icon: :check, label: "Fine" },
    with_tricks: { icon: :droplet, label: "With tricks" },
    needs_help: { icon: :alert, label: "Needs watering" },
    pick: { icon: :scissors, label: "Pick first" }
  }.freeze

  # One row per crop: how it will do while you're away
  def trip_crop_items(crops)
    crops.map do |crop|
      verdict = TRIP_VERDICTS.fetch(crop[:verdict])
      { icon: verdict[:icon], label: crop[:name], value: verdict[:label], note: crop[:note],
        note_variant: (:warn if crop[:verdict] == :needs_help) }
    end
  end

  def trip_tip_items(tips)
    tips.map { |tip| tip.slice(:icon, :title, :text) }
  end
end
