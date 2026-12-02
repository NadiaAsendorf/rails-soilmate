# The numbers the My Space screen shows for a space and its active plan.
#
#   SpaceOverview.new(space, plan).call
#   # => { planted_m2: 4.2, planted_percent: 70, light_ok: true,
#   #      containers: [["Pot", 2]], crops: [{ planting:, percent:, days_left: }],
#   #      ready_count: 1, upcoming_tasks: [...] }
#
# plan may be nil (no plan yet): everything planted is then empty.
class SpaceOverview
  UPCOMING_TASKS_SHOWN = 5

  def initialize(space, plan, today: Date.today)
    @space = space
    @plan = plan
    @today = today
  end

  def call
    {
      planted_m2: planted_m2,
      planted_percent: planted_percent,
      light_ok: light_ok?,
      containers: containers,
      crops: crops,
      ready_count: crops.count { |crop| crop[:days_left]&.zero? },
      upcoming_tasks: upcoming_tasks
    }
  end

  private

  def upcoming_tasks
    return [] if @plan.nil?

    @plan.tasks.pending.where(due_on: @today..).order(:due_on, :id).limit(UPCOMING_TASKS_SHOWN).to_a
  end

  def plantings
    @plantings ||= @plan ? @plan.plantings.includes(:crop).order(:planted_on).to_a : []
  end

  def crops
    @crops ||= plantings.map { |planting| crop_progress(planting) }
  end

  def planted_m2
    plantings.sum { |planting| planting.area_m2.to_f }.round(1)
  end

  def planted_percent
    return 0 if @space.area_m2.to_f.zero?

    (planted_m2 * 100 / @space.area_m2.to_f).round.clamp(0, 100)
  end

  # Enough sun for every crop that has a minimum set
  def light_ok?
    return true if @space.sun_hours_per_day.nil?

    plantings.all? { |planting| planting.crop.sun_hours_min.to_i <= @space.sun_hours_per_day }
  end

  # [["Pot", 2], ["Raised bed", 1]], most used first
  def containers
    plantings.map { |planting| planting.container.to_s.strip.capitalize.presence || "Planter" }
             .tally.sort_by { |name, count| [-count, name] }
  end

  # How far a planting is from planting day to its expected harvest
  def crop_progress(planting)
    { planting: planting, percent: growth_percent(planting), days_left: days_left(planting) }
  end

  def growth_percent(planting)
    start = planting.planted_on
    finish = planting.expected_harvest_on
    return 0 if start.nil? || finish.nil?
    return 100 if finish <= start

    ((@today - start).to_f * 100 / (finish - start)).round.clamp(0, 100)
  end

  def days_left(planting)
    return nil if planting.expected_harvest_on.nil?

    [(planting.expected_harvest_on - @today).to_i, 0].max
  end
end
