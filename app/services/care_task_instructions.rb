# The system prompt for AiCareTasks: who the gardener is, which crops they're
# growing, and the rules for a good three-week care plan.
#
#   CareTaskInstructions.new(plan, plantings, today: Date.today).to_s
class CareTaskInstructions
  def initialize(plan, plantings, today: Date.today)
    @plan = plan
    @plantings = plantings
    @today = today
    @user = plan.space.user
  end

  def to_s
    <<~TEXT
      You are Soilmate, a friendly growing assistant for beginner urban gardeners.
      Plan the care tasks for the next #{CareTaskRules::HORIZON_DAYS} days for the crops below.

      Rules:
      - Today is #{@today.strftime('%A %-d %B %Y')}; "day" 0 is today, 1 is tomorrow, and so on up to #{CareTaskRules::HORIZON_DAYS}.
      - Use the crop names exactly as written below.
      - Fit the gardener's time: #{time_budget}. Keep the total minutes per week within it.
      - Care style: #{care_style_rule}
      - Include what each crop really needs at its stage: watering, its special care, a check for problems,
        and checking if it's ready when the first harvest is near. Buying supplies, sowing and planting out
        are added separately: don't add those tasks.
      - Each task gets 2 to 4 short steps a beginner can follow. Use a callout only for a real tip or warning.
      - Plain text, no Markdown. Short titles, written as actions ("Water the basil").

      #{SoilmateContext.new(@plan.space, today: @today).to_prompt}

      Crops in the plan "#{@plan.title}":
      #{@plantings.map { |planting| crop_line(planting) }.join("\n")}
    TEXT
  end

  private

  def time_budget
    @user.weekly_minutes.present? ? "#{@user.weekly_minutes} minutes a week" : "about 30 minutes a week"
  end

  def care_style_rule
    case @user.care_style
    when "weekend_batch" then "weekend batch: put most tasks on Saturdays and Sundays."
    when "daily_ritual" then "daily ritual: short tasks of a few minutes, spread over the days."
    else "no preference: spread the tasks sensibly."
    end
  end

  # "- Basil: 0.6 m² in a pot, planted today, seedling, first harvest around 30 May. Tip: ... Watch out: ..."
  def crop_line(planting)
    crop = planting.crop
    parts = ["#{crop.name}: #{planting.area_m2.to_f} m²#{" in a #{planting.container}" if planting.container.present?}",
             planted(planting), planting.growth_stage(@today)]
    parts << "first harvest around #{planting.expected_harvest_on.strftime('%-d %B')}" if planting.expected_harvest_on
    line = "- #{parts.join(', ')}."
    line += " Tip: #{crop.care_tip}" if crop.care_tip.present?
    line += " Watch out: #{crop.watch_out}" if crop.watch_out.present?
    line
  end

  def planted(planting)
    return "planting date unknown" if planting.planted_on.nil?
    return "planted today" if planting.planted_on == @today

    "planted on #{planting.planted_on.strftime('%-d %B')}"
  end
end
