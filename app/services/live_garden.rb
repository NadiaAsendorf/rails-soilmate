# Everything the live garden card on My Space shows for one space: which drawing to use, the crops that are
# growing (how far, ready to pick, a missed task), the space's size and the sky right now.
#
#   LiveGarden.new(space, plan, crops: space_overview[:crops]).call
#   # => { view: :planter,                      # :planter (a few crops), :balcony (more) or :empty (none)
#   #      length_m: 2.5, width_m: 1.6,         # Space#length_and_width
#   #      soil: :medium,                       # how deep the planter's soil is drawn: :shallow, :medium, :deep
#   #      sky: :sun, night: false,             # :sun, :partly, :cloud, :drizzle, :rain, :storm or :snow
#   #      crops: [{ planting:, crop:, name:, percent:, days_left:, ready:, seedling:, fruiting:,
#   #                overdue_task:, low_sun:, picked: }, ...], # overdue_task: the crop's oldest missed task,
#   #                                           # or nil; low_sun: it wants more sun than the space gets;
#   #                                           # picked: harvested in the last REGROW_DAYS (so not ready now)
#   #      ready_count: 1, low_sun: false,      # low_sun: true when it's so for any crop (the header's pill)
#   #      planter: PlanterLayout result,       # always: phones show the planter even for many crops
#   #      balcony: IsoBalcony result }         # for :balcony (tablets and laptops)
#
# crops come from SpaceOverview (planting, percent, days_left), so the numbers match the crop tiles.
# The weather comes from WeatherNow (kept 30 minutes), the same answer as the weather pill in the top bar, so
# they never disagree. Without it the sky is a plain sunny day.
class LiveGarden
  # Up to this many crops fit one planter seen from the side; more get the whole space in 3D
  PLANTER_MAX_CROPS = 4

  # WeatherNow's icon -> the sky we draw
  SKIES = { sun: :sun, cloud_sun: :partly, cloud: :cloud, fog: :cloud, rain: :rain, storm: :storm,
            snow: :snow }.freeze
  # From this chance of rain today (%) the garden shows rain, even if it isn't raining yet
  RAIN_CHANCE_PERCENT = 70
  # Weather codes for a downpour: heavy rain, heavy freezing rain, violent showers (thunderstorms are :storm)
  HEAVY_RAIN_CODES = [65, 67, 82].freeze
  # After a harvest a crop shows as just picked (no "Pick me!", no fruit) for this many days, then it's ready
  # again if it still is (its stage or its expected harvest day). Finished crops are set to "done" and leave.
  REGROW_DAYS = 7
  # Without a soil depth, what the plants grow in decides how deep the planter's soil is drawn
  DEEP_SOIL_METHODS = %w[raised_bed in_ground].freeze
  SHALLOW_SOIL_METHODS = %w[railing_boxes vertical].freeze

  def initialize(space, plan, crops:, today: Date.today)
    @space = space
    @plan = plan
    @all_crops = crops
    @today = today
  end

  def call
    length, width = @space.length_and_width
    garden = { view: view, length_m: length, width_m: width, soil: soil, sky: sky, night: night?, crops: crops,
               ready_count: crops.count { |crop| crop[:ready] }, low_sun: crops.any? { |crop| crop[:low_sun] } }
    areas = crops.map { |crop| crop[:planting].area_m2.to_f }
    garden[:planter] = PlanterLayout.new(length_m: length, width_m: width, areas: areas).call
    garden[:balcony] = IsoBalcony.new(length_m: length, width_m: width, areas: areas).call if view == :balcony
    garden
  end

  private

  def view
    return :empty if crops.empty?

    crops.size <= PLANTER_MAX_CROPS ? :planter : :balcony
  end

  # The space's soil depth, or else a guess from what the plants grow in (a raised bed wins over railing boxes)
  def soil
    return @space.soil_depth.to_sym if @space.soil_depth
    return :deep if @space.grows_in?(*DEEP_SOIL_METHODS)
    return :shallow if @space.grows_in?(*SHALLOW_SOIL_METHODS)

    :medium
  end

  # Growing crops only: finished ones (stage done) and dead ones aren't in the garden any more
  def crops
    @crops ||= @all_crops.reject { |crop| crop[:planting].done? || crop[:planting].died? }
                         .map { |crop| details(crop) }
  end

  def details(crop)
    planting = crop[:planting]
    stage = planting.growth_stage(@today) # follows the days unless picked by hand
    picked = picked_recently?(planting)
    ready = !picked && ready?(stage, crop[:days_left])
    { planting: planting, crop: planting.crop, name: planting.crop.name, percent: crop[:percent],
      days_left: crop[:days_left], ready: ready, picked: picked, seedling: stage == "seedling" && !ready,
      fruiting: !picked && (ready || stage == "fruiting" || crop[:percent].to_i >= 60),
      overdue_task: overdue_tasks[planting.id], low_sun: low_sun?(planting.crop) }
  end

  # Harvest-ready: its stage says so or its expected harvest day has come
  def ready?(stage, days_left)
    stage == "harvesting" || days_left&.zero? || false
  end

  # Harvested in the last REGROW_DAYS days
  def picked_recently?(planting)
    last = last_harvests[planting.id]
    last.present? && last > @today - REGROW_DAYS
  end

  # Each planting's latest harvest day, in one query
  def last_harvests
    @last_harvests ||= Harvest.where(planting_id: @all_crops.map { |crop| crop[:planting].id })
                              .group(:planting_id).maximum(:harvested_on)
  end

  # The crop wants more hours of direct sun than the space gets (unknown sun hours: no warning)
  def low_sun?(crop)
    sun = @space.sun_hours_per_day
    sun.present? && crop.sun_hours_min.present? && crop.sun_hours_min > sun
  end

  # Each planting's oldest missed task (Task.missed: pending from the last days, not waterings or weather)
  def overdue_tasks
    @overdue_tasks ||= if @plan
                         @plan.tasks.missed(@today).where.not(planting_id: nil).reorder(:due_on, :id)
                              .group_by(&:planting_id).transform_values(&:first)
                       else
                         {}
                       end
  end

  def weather
    return @weather if defined?(@weather)

    @weather = (WeatherNow.new(latitude: @space.latitude, longitude: @space.longitude).call if located?)
  end

  def located?
    @space.latitude.present? && @space.longitude.present?
  end

  def sky
    return :sun if weather.nil?

    sky = SKIES.fetch(weather[:icon], :sun)
    return :snow if sky == :snow
    return :storm if sky == :storm || HEAVY_RAIN_CODES.include?(weather[:code])
    return :drizzle if weather[:condition] == "Drizzle"
    return :rain if sky == :rain || weather[:rain_chance].to_i >= RAIN_CHANCE_PERCENT

    sky
  end

  def night?
    weather.present? && weather[:day] == false
  end
end
