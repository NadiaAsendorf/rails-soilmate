# Away mode: will the plants make it through the trip, and what to prepare? One verdict for the
# trip, one per crop, and the tips that fit (the before-trip task's steps and the Profile page).
#
#   TripPrep.new(user).call
#   # => nil without a trip, else
#   #    { days: 10, verdict: :needs_help, headline: "Ask someone to water while you're away",
#   #      text: "Cherry Tomato won't last 10 days without water. Ask someone to water about every 2 days.",
#   #      crops: [{ name: "Cherry Tomato", space_name: "Balcony", days_alone: 2, verdict: :needs_help, note: "..." }],
#   #      tips: [{ title: "Water deeply", text: "..." }, ...] }
#
# How long a crop lasts alone: its dry_days (seeded, a grown plant in a pot in summer), doubled in
# the ground, tripled in the cold months (outdoors), halved for seedlings. Watering tricks (bottle,
# wick, covered soil) roughly double that; longer than that, someone has to water.
class TripPrep
  # From best to worst. :pick is for quick tray crops (cress, microgreens): pick them before you go
  # and sow again when you're back, so they never call for a plant sitter.
  VERDICTS = %i[fine with_tricks needs_help].freeze
  TRICKS_FACTOR = 2
  LONG_TRIP_DAYS = 14 # from here on, a drip watering kit is worth it
  DEFAULT_DRY_DAYS = { "leafy" => 2, "herb" => 3, "fruit" => 2, "veg" => 3 }.freeze
  IN_GROUND_KINDS = %w[garden allotment].freeze

  HEADLINES = {
    fine: "Your plants should be fine on their own",
    with_tricks: "Your plants can make it with a few tricks",
    needs_help: "Ask someone to water while you're away"
  }.freeze

  def initialize(user)
    @user = user
  end

  def call
    return nil if @user.away_dates.nil?

    crops = plantings.map { |planting| crop_outlook(planting) }
    verdict = crops.map { |crop| crop[:verdict] }.grep_v(:pick).max_by { |name| VERDICTS.index(name) } || :fine
    { days: trip_days, verdict: verdict, headline: HEADLINES[verdict], text: summary(verdict, crops),
      crops: crops, tips: TripTips.new(verdict: verdict, days: trip_days, indoors: all_indoors?,
                                       every: watering_interval(crops)).call }
  end

  private

  def trip_days
    (@user.away_until - @user.away_from).to_i + 1
  end

  def plantings
    @plantings ||= Planting.joins(:plan).merge(@user.plans.active)
                           .includes(:crop, plan: :space).reject { |planting| planting.done? || planting.died? }
  end

  def crop_outlook(planting)
    days = days_alone(planting)
    verdict = verdict_for(days)
    verdict = :pick if verdict == :needs_help && tray_crop?(planting.crop)
    { name: planting.crop.name, space_name: planting.plan.space.name, days_alone: days, verdict: verdict,
      note: note_for(verdict, days) }
  end

  def verdict_for(days_alone)
    if trip_days <= days_alone then :fine
    elsif trip_days <= days_alone * TRICKS_FACTOR then :with_tricks
    else :needs_help
    end
  end

  def days_alone(planting)
    crop = planting.crop
    space = planting.plan.space
    days = crop.dry_days || DEFAULT_DRY_DAYS.fetch(crop.category, 2)
    days *= 2 if space.kind.in?(IN_GROUND_KINDS) # deep soil holds water much longer than a pot
    days *= 3 if cold_outdoors?(space)           # little sun and evaporation
    days = (days / 2.0).ceil if planting.growth_stage == "seedling" # tiny roots dry out fast
    days
  end

  def cold_outdoors?(space)
    !space.windowsill? && GrowingSeason.new(latitude: space.latitude, date: @user.away_from).cold?
  end

  # Quick tray crops (cress, microgreens, pea shoots: no sowing months) regrow in days
  def tray_crop?(crop)
    crop.sow_from_month.nil?
  end

  def note_for(verdict, days)
    case verdict
    when :fine then "Fine on its own"
    when :with_tricks then "Fine with a water bottle or a wick"
    when :pick then "Pick it before you go and sow it again when you're back"
    else "Water about every #{days} #{'day'.pluralize(days)}"
    end
  end

  def summary(verdict, crops)
    return "One deep watering before you go is enough for #{trip_days} days." if verdict == :fine
    return "With a few tricks they'll last the #{trip_days} days." if verdict == :with_tricks

    thirsty = crops.select { |crop| crop[:verdict] == :needs_help }.map { |crop| crop[:name] }.uniq
    every = watering_interval(crops)
    "#{thirsty.to_sentence} won't last #{trip_days} days without water. " \
      "Ask someone to water about every #{every} #{'day'.pluralize(every)}."
  end

  # How often a plant sitter should come: as often as the thirstiest plant needs (trays are picked)
  def watering_interval(crops)
    crops.reject { |crop| crop[:verdict] == :pick }.map { |crop| crop[:days_alone] }.min || trip_days
  end

  def all_indoors?
    plantings.any? && plantings.all? { |planting| planting.plan.space.windowsill? }
  end
end
