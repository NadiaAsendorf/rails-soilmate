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
  VERDICTS = %i[fine with_tricks needs_help].freeze # from best to worst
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
    verdict = crops.map { |crop| crop[:verdict] }.max_by { |name| VERDICTS.index(name) } || :fine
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
                           .includes(:crop, plan: :space).reject(&:done?)
  end

  def crop_outlook(planting)
    days = days_alone(planting)
    verdict = verdict_for(days)
    { name: planting.crop.name, space_name: planting.plan.space.name, days_alone: days, verdict: verdict,
      note: note_for(planting, verdict, days) }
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
    days = (days / 2.0).ceil if planting.seedling? # tiny roots dry out fast
    days
  end

  def cold_outdoors?(space)
    !space.windowsill? && GrowingSeason.new(latitude: space.latitude, date: @user.away_from).cold?
  end

  def note_for(planting, verdict, days)
    return "Fine on its own" if verdict == :fine
    return "Fine with a water bottle or a wick" if verdict == :with_tricks
    # Quick tray crops (cress, microgreens) regrow in days: easier to pick and sow again
    return "Pick it before you go and sow it again when you're back" if planting.crop.sow_from_month.nil?

    "Water about every #{days} #{'day'.pluralize(days)}"
  end

  def summary(verdict, crops)
    return "One deep watering before you go is enough for #{trip_days} days." if verdict == :fine
    return "With a few tricks they'll last the #{trip_days} days." if verdict == :with_tricks

    thirsty = crops.select { |crop| crop[:verdict] == :needs_help }.map { |crop| crop[:name] }.uniq
    every = watering_interval(crops)
    "#{thirsty.to_sentence} won't last #{trip_days} days without water. " \
      "Ask someone to water about every #{every} #{'day'.pluralize(every)}."
  end

  # How often a plant sitter should come: as often as the thirstiest plant needs
  def watering_interval(crops)
    crops.map { |crop| crop[:days_alone] }.min || trip_days
  end

  def all_indoors?
    plantings.any? && plantings.all? { |planting| planting.plan.space.windowsill? }
  end
end
