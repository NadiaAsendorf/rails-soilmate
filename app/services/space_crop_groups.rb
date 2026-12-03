# The crops growing in several spaces, grouped by space, for My Space's
# "In your other spaces" section.
#
#   SpaceCropGroups.new(other_spaces).call
#   # => [{ space: rooftop, crops: [{ planting:, percent:, days_left: }, ...] }, ...]
#
# Spaces without an active plan are left out. Crop numbers come from SpaceOverview.
class SpaceCropGroups
  def initialize(spaces, today: Date.today)
    @spaces = spaces
    @today = today
  end

  def call
    @spaces.filter_map do |space|
      plan = space.plans.active.first
      next if plan.nil?

      { space: space, crops: SpaceOverview.new(space, plan, today: @today).call[:crops] }
    end
  end
end
