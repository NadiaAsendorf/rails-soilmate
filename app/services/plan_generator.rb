# Builds a growing plan for a space: picks crops that fit, plants them,
# schedules a first week of tasks and fills in the impact estimates.
#
#   plan = PlanGenerator.new(space).call
#   plan.persisted? # => true, or false with plan.errors explaining why
#
# Simple rules decide which crops *can* grow (enough sun, sowing season).
# The AI (AiCropPicker) then chooses which of those suit the gardener best and
# writes a summary. Without an AI answer, the simple rules choose instead.
class PlanGenerator
  MAX_CROPS = 3
  WATERING_DAYS = [2, 4, 6].freeze # days after sowing

  def initialize(space, today: Date.today)
    @space = space
    @today = today
  end

  def call
    plan = Plan.new(space: @space, title: plan_title, starts_on: @today)
    candidates = suitable_crops

    if candidates.empty?
      plan.errors.add(:base, "No crops fit this space right now. Try again next month!")
    else
      choice = choose_crops(candidates)
      plan.summary = choice[:summary]
      save_plan_with_crops(plan, choice[:crops])
    end
    plan
  end

  private

  # => { crops: [...], summary: "..." }
  def choose_crops(candidates)
    AiCropPicker.new(@space, candidates, today: @today).call || rule_based_choice(candidates)
  end

  def rule_based_choice(candidates)
    crops = candidates.first(MAX_CROPS)
    names = crops.map(&:name).sort.to_sentence
    { crops: crops, summary: "A starter plan with #{names}, picked for your sun and the season." }
  end

  # All or nothing: if any planting or task fails, no half-made plan is saved
  def save_plan_with_crops(plan, crops)
    Plan.transaction do
      crops.each { |crop| build_planting(plan, crop, crops.size) }
      plan.assign_attributes(PlanEstimates.new(plan).call)
      plan.save!
      plan.plantings.each { |planting| create_first_week_tasks(plan, planting) }
    end
  end

  def plan_title
    "#{@space.name} – #{@today.strftime('%B %Y')}"
  end

  # All crops with enough sun and in their sowing season, favourites first
  def suitable_crops
    crops = Crop.all.select { |crop| enough_sun?(crop) && sowing_season?(crop) }
    crops.sort_by { |crop| [liked?(crop) ? 0 : 1, crop.name] }
  end

  def enough_sun?(crop)
    return true if @space.sun_hours_per_day.nil? || crop.sun_hours_min.nil?

    crop.sun_hours_min <= @space.sun_hours_per_day
  end

  def sowing_season?(crop)
    from = crop.sow_from_month
    to = crop.sow_to_month
    return true if from.nil? || to.nil?

    month = @today.month
    if from <= to
      month.between?(from, to)
    else
      # The season runs over New Year, e.g. September to February
      month >= from || month <= to
    end
  end

  # "tomatoes, basil" likes the crop "Cherry Tomato"
  def liked?(crop)
    liked_words.any? { |word| crop.name.downcase.include?(word.singularize) }
  end

  def liked_words
    @liked_words ||= @space.user.food_preferences.to_s.downcase.scan(/[a-z]{3,}/)
  end

  def build_planting(plan, crop, crop_count)
    plan.plantings.build(
      crop: crop,
      area_m2: (@space.area_m2.to_f / crop_count).round(2),
      planted_on: @today,
      expected_harvest_on: @today + crop.days_to_harvest.to_i
    )
  end

  def create_first_week_tasks(plan, planting)
    create_sowing_task(plan, planting)
    WATERING_DAYS.each { |day| create_watering_task(plan, planting, @today + day) }
  end

  def create_sowing_task(plan, planting)
    plan.tasks.create!(
      planting: planting, title: "Sow the #{planting.crop.name.downcase}", due_on: @today,
      description: "Sow the seeds following the depth on the seed packet and water gently.",
      priority: "important", time_of_day: "morning", duration_min: 15
    )
  end

  def create_watering_task(plan, planting, due_on)
    plan.tasks.create!(
      planting: planting, title: "Water the #{planting.crop.name.downcase}", due_on: due_on,
      description: "Water at the base when the top 2 cm of soil feel dry.",
      kind: "watering", time_of_day: "morning", duration_min: 5
    )
  end
end
