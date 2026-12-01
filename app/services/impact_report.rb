# Actual harvest numbers for the Impact screen, computed from logged harvests.
# (Expected yearly numbers are already stored on the plan as estimated_*.)
#
#   ImpactReport.new(plan).call
#   # => { harvested_g: 14800, weekly_bars: [...5 weeks...], week_change_percent: 28,
#   #      recent_harvests: [...] }
class ImpactReport
  WEEKS_SHOWN = 5
  RECENT_COUNT = 3

  def initialize(plan, today: Date.today)
    @plan = plan
    @today = today
  end

  def call
    {
      harvested_g: harvests.sum(:weight_g),
      weekly_bars: weekly_bars,
      week_change_percent: week_change_percent,
      recent_harvests: harvests.includes(planting: :crop).order(harvested_on: :desc, created_at: :desc)
                               .limit(RECENT_COUNT).to_a
    }
  end

  private

  def harvests
    @plan.harvests
  end

  # Mondays of the last 5 weeks, oldest first
  def week_starts
    this_week = @today.beginning_of_week
    (WEEKS_SHOWN - 1).downto(0).map { |weeks_ago| this_week - weeks_ago.weeks }
  end

  def grams_per_week
    @grams_per_week ||= week_starts.index_with do |monday|
      harvests.where(harvested_on: monday..monday.end_of_week).sum(:weight_g)
    end
  end

  # Bar heights are a percentage of the best week, so the chart always fills up
  def weekly_bars
    best = [grams_per_week.values.max.to_i, 1].max
    grams_per_week.map do |monday, grams|
      current = monday == @today.beginning_of_week
      { label: current ? "This Wk" : "W#{monday.cweek}", grams: grams,
        height: [(grams * 100.0 / best).round, 8].max, current: current }
    end
  end

  # This week compared with last week; nil when last week had no harvest
  def week_change_percent
    last_week, this_week = grams_per_week.values.last(2)
    return nil if last_week.to_i.zero?

    ((this_week - last_week) * 100.0 / last_week).round
  end
end
