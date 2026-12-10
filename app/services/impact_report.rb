# Actual harvest numbers for the Impact screen's monthly chart, computed from logged harvests of
# all the gardener's plans: every space and earlier seasons too, so no month looks empty just because
# it was picked in an archived plan. (Expected numbers are stored on the plans as estimated_*.)
#
#   ImpactReport.new(user_plans).call
#   # => { harvested_g: 14800, monthly_bars: [...6 months...], month_change_percent: 28,
#   #      recent_harvests: [...] }
class ImpactReport
  MONTHS_SHOWN = 6
  RECENT_COUNT = 3

  def initialize(plans, today: Date.today)
    @plans = plans
    @today = today
  end

  def call
    {
      harvested_g: harvests.sum(:weight_g),
      monthly_bars: monthly_bars,
      month_change_percent: month_change_percent,
      recent_harvests: harvests.includes(planting: :crop).order(harvested_on: :desc, created_at: :desc)
                               .limit(RECENT_COUNT).to_a
    }
  end

  private

  def harvests
    Harvest.for_plans(@plans)
  end

  # The 1st of each of the last 6 months, oldest first
  def month_starts
    this_month = @today.beginning_of_month
    (MONTHS_SHOWN - 1).downto(0).map { |months_ago| this_month - months_ago.months }
  end

  def grams_per_month
    @grams_per_month ||= month_starts.index_with do |first_day|
      harvests.where(harvested_on: first_day..first_day.end_of_month).sum(:weight_g)
    end
  end

  # Bar heights are a percentage of the best month, so the chart always fills up.
  # Empty months get a small stub (8%) so they still show.
  def monthly_bars
    best = [grams_per_month.values.max.to_i, 1].max
    grams_per_month.map do |first_day, grams|
      { label: first_day.strftime("%b"), grams: grams,
        height: [(grams * 100.0 / best).round, 8].max, current: first_day == @today.beginning_of_month }
    end
  end

  # This month compared with last month; nil when last month had no harvest
  def month_change_percent
    last_month, this_month = grams_per_month.values.last(2)
    return nil if last_month.to_i.zero?

    ((this_month - last_month) * 100.0 / last_month).round
  end
end
