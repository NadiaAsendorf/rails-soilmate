require "rails_helper"

RSpec.describe NotificationFeed do
  let(:plan) { create(:plan) }
  let(:today) { Date.new(2026, 5, 20) }

  subject(:feed) { described_class.new([plan], today: today).call }

  # The kinds in the feed, in order
  def kinds
    feed.map { |notification| notification[:kind] }
  end

  it "is empty when there is nothing to say" do
    expect(feed).to eq([])
  end

  it "warns about each pending weather alert, today or later" do
    frost = create(:task, plan: plan, kind: "weather_alert", title: "Frost tonight", due_on: today)
    create(:task, plan: plan, kind: "weather_alert", due_on: today, status: "done")
    create(:task, plan: plan, kind: "weather_alert", due_on: today - 1) # out of date

    expect(feed).to contain_exactly(include(kind: :weather_alert, task: frost, urgent: true))
  end

  it "counts the tasks missed in the last days" do
    create_list(:task, 2, plan: plan, kind: "care", due_on: today - 2)

    expect(feed).to contain_exactly(include(kind: :missed_tasks, count: 2, urgent: true))
  end

  it "lists the crops that are ready to pick" do
    ready = create(:planting, plan: plan, expected_harvest_on: today - 1)
    create(:planting, plan: plan, expected_harvest_on: today + 30)

    expect(feed).to contain_exactly(include(kind: :ready_to_harvest, planting: ready, urgent: true))
  end

  it "sums up today's tasks still to do, without the weather alerts" do
    create(:task, plan: plan, due_on: today, duration_min: 10)
    create(:task, plan: plan, due_on: today, duration_min: 5)
    create(:task, plan: plan, due_on: today, status: "done")

    expect(feed).to contain_exactly(include(kind: :todays_tasks, count: 2, minutes: 15, urgent: false))
  end

  it "sums up the harvests of the last 7 days" do
    planting = create(:planting, plan: plan)
    create(:harvest, planting: planting, harvested_on: today, weight_g: 400)
    create(:harvest, planting: planting, harvested_on: today - 6, weight_g: 240)
    create(:harvest, planting: planting, harvested_on: today - 7, weight_g: 999) # last week

    expect(feed).to contain_exactly(include(kind: :weekly_harvest, weight_g: 640, urgent: false))
  end

  # Each notification says when it appeared, so the bell can count the new ones
  describe "when each notification appeared (:at)" do
    it "uses the time a weather alert was created" do
      alert = create(:task, plan: plan, kind: "weather_alert", due_on: today)

      expect(feed.first[:at]).to eq(alert.created_at)
    end

    it "uses the start of the day after a task was due, when it became missed" do
      create(:task, plan: plan, kind: "care", due_on: today - 3)
      create(:task, plan: plan, kind: "care", due_on: today - 2)

      expect(feed.first[:at]).to eq((today - 1).beginning_of_day)
    end

    it "uses the start of the expected harvest day for a crop that is ready" do
      create(:planting, plan: plan, expected_harvest_on: today - 2)

      expect(feed.first[:at]).to eq((today - 2).beginning_of_day)
    end

    it "uses the start of today for today's tasks" do
      create(:task, plan: plan, due_on: today)

      expect(feed.first[:at]).to eq(today.beginning_of_day)
    end

    it "uses the newest harvest for the weekly summary" do
      planting = create(:planting, plan: plan)
      create(:harvest, planting: planting, harvested_on: today, created_at: 2.hours.ago)
      newest = create(:harvest, planting: planting, harvested_on: today)

      expect(feed.first[:at]).to eq(newest.created_at)
    end
  end

  describe "#new_count" do
    it "counts every notification when the user never opened the page" do
      create(:task, plan: plan, due_on: today)
      create(:task, plan: plan, kind: "weather_alert", due_on: today)

      expect(described_class.new([plan], today: today).new_count(nil)).to eq(2)
    end

    it "only counts what appeared after the user last opened the page" do
      create(:task, plan: plan, due_on: today) # today's tasks: at the start of today
      create(:task, plan: plan, kind: "weather_alert", due_on: today) # created just now

      seen_at = today.beginning_of_day + 1.minute
      expect(described_class.new([plan], today: today).new_count(seen_at)).to eq(1)
    end
  end

  # The most urgent things come first
  it "puts weather, missed tasks and harvests before the daily summary" do
    planting = create(:planting, plan: plan, expected_harvest_on: today)
    create(:harvest, planting: planting, harvested_on: today)
    create(:task, plan: plan, due_on: today)
    create(:task, plan: plan, kind: "care", due_on: today - 1)
    create(:task, plan: plan, kind: "weather_alert", due_on: today)

    expect(kinds).to eq(%i[weather_alert missed_tasks ready_to_harvest todays_tasks weekly_harvest])
  end

  # Admins also hear about the crops the AI added that wait for their review
  describe "for admins" do
    let!(:malabar) { create(:crop, :from_ai, name: "Malabar Spinach", created_at: Time.zone.local(2026, 5, 19, 9)) }
    let!(:kohlrabi) { create(:crop, :from_ai, name: "Kohlrabi", created_at: Time.zone.local(2026, 5, 20, 8)) }

    def admin_feed(plans = [plan])
      described_class.new(plans, today: today, admin: true).call
    end

    it "counts the crops waiting for review, new when the latest one was added" do
      create(:crop, :from_ai, status: "approved")

      expect(admin_feed).to contain_exactly(
        include(kind: :crops_to_review, names: ["Malabar Spinach", "Kohlrabi"], urgent: true,
                at: Time.zone.local(2026, 5, 20, 8))
      )
    end

    it "tells an admin even when they have no plan" do
      expect(admin_feed([]).map { |notification| notification[:kind] }).to eq([:crops_to_review])
    end

    it "says nothing to gardeners who aren't admins" do
      expect(feed).to eq([])
    end
  end
end
