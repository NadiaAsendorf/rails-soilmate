# Runs every day (see config/recurring.yml): plans the next weeks of care for every active plan
# that is running out of tasks (CareTaskTopUp), so the calendar never just stops.
class CareTaskTopUpJob < ApplicationJob
  queue_as :default

  def perform
    Plan.active.find_each { |plan| CareTaskTopUp.new(plan).call }
  end
end
