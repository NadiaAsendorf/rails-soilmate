require "rails_helper"

# On Heroku, Solid Queue runs as threads inside the Puma process (config/puma.rb, async mode),
# so web requests and background jobs share one database connection pool. If the pool is too
# small, a request or a job waits for a free connection and fails after a few seconds.
RSpec.describe "Solid Queue inside Puma (production)" do
  let(:puma_threads) { ENV.fetch("RAILS_MAX_THREADS", 3).to_i } # same default as config/puma.rb
  let(:queue_config) { Rails.application.config_for(:queue, env: "production") }
  let(:job_threads) { queue_config[:workers].sum { |worker| worker[:threads] } }
  # Solid Queue's own threads: the worker's polling, the dispatcher, the scheduler and their heartbeats.
  let(:solid_queue_threads) { 5 }
  let(:db_config) { ActiveRecord::Base.configurations.configs_for(env_name: "production").first }

  it "runs few job threads, to keep memory low on a 512 MB dyno" do
    expect(job_threads).to be <= 2
  end

  it "has a database pool big enough for Puma, the jobs and Solid Queue itself" do
    expect(db_config.max_connections).to be >= puma_threads + job_threads + solid_queue_threads
  end
end
