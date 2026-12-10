require "rails_helper"

# The animated live garden card on My Space, under each space's card (spaces/_live_garden, LiveGarden)
RSpec.describe "Live garden card", type: :request do
  let(:user) { create(:user) }
  let(:space) { create(:space, user: user, kind: "balcony", length_m: 2.5, width_m: 1.6) }
  let(:plan) { create(:plan, space: space) }

  before { sign_in user }

  def plant(name, sun_hours_min: nil, **attributes)
    crop = create(:crop, name: name, **{ sun_hours_min: }.compact)
    create(:planting, plan: plan, crop: crop, area_m2: 0.4, stage: "growing", stage_chosen: true,
                      planted_on: Date.today - 10, expected_harvest_on: Date.today + 30, **attributes)
  end

  def card
    get space_path(space)
    response.body[%r{<section class="sm-live-garden.*?</section>\s*<!-- /live garden -->}m]
  end

  # Phones have no hover, so the signs are explained in a popover opened by a ? button in the head
  it "explains what the signs mean behind a ? button" do
    plant("Basil")

    expect(card).to include('aria-label="What do the signs mean?"', %(popovertarget="live-garden-legend-#{space.id}"))
    legend = response.body[%r{<div popover id="live-garden-legend-#{space.id}".*?</ul>}m]
    expect(legend).to include("What the signs mean", "A task is waiting", "Orange means ready")
  end

  # Visual: each row shows the sign itself (the red !, the Pick me! tag, the bars...) and one short line,
  # no names to learn
  it "shows each sign itself next to a short line, without titles" do
    plant("Basil")

    get space_path(space)

    legend = response.body[%r{<div popover id="live-garden-legend-#{space.id}".*?</ul>}m]
    expect(legend).to include("sm-sign__alert", "sm-sign__pick", "Pick me!", "sm-sign__bar", "sm-sign__tap",
                              "Low sun", "sm-sign__sky")
    expect(legend.scan('class="sm-sign"').size).to eq(LiveGardenHelper::LEGEND.size)
    expect(legend).not_to include("Red !", "Growth bar", "sm-guide-list")
  end

  # The head's buttons are the size of its pills: ? first (grey), the red LIVE badge, "1 ready", then Edit space
  it "lines up ?, LIVE, the ready pill and Edit space, all the pills' size" do
    plant("Basil", stage: "harvesting", expected_harvest_on: Date.today)

    aside = card[%r{<div class="sm-live-garden__aside">.*?</div>}m]
    order = ["What do the signs mean?", "sm-live-garden__live", "1 ready", "Edit space"].map do |text|
      aside.index(text)
    end
    expect(order).to all(be_an(Integer)) # all four are there
    expect(order).to eq(order.sort)
    expect(aside).to match(/class="sm-btn sm-btn--ghost sm-btn--sm sm-live-garden__help"/)
    expect(aside).to match(/class="sm-btn sm-btn--soft sm-btn--sm sm-live-garden__edit"/)
    expect(aside).to match(%r{<span class="sm-live-garden__live">.*LIVE</span>}m)
  end

  # In the space's own card, so it's clear it belongs to that space, under the crops
  it "sits inside the space's card, under its crops" do
    plant("Basil")

    get space_path(space)

    in_card = %r{sm-space-card.*sm-crop-tile.*<section class="sm-live-garden.*<!-- /space card -->}m
    expect(response.body).to match(in_card)
  end

  context "with up to #{LiveGarden::PLANTER_MAX_CROPS} crops" do
    before do
      plant("Cherry Tomato")
      plant("Basil")
      plant("Rocket")
    end

    it "shows the planter from the side, drawn to scale: plants, roots and growth meters" do
      expect(card).to include("Inside your planter", "sm-planter", "sm-planter__roots", "sm-meter",
                              "--planter-width: 83.33") # 2.5 m of the 3 m that fill the scene
      expect(card).not_to include("Your mini balcony")
    end

    # The meter stands beside the plant (absolutely placed), so the plant stays centred above its roots
    it "keeps each plant centred above its roots, with the meter beside it" do
      expect(card.scan(/<div class="sm-planter__stand">\s*<div class="sm-plant /).size).to eq(3)
      expect(card).to match(%r{sm-planter__stand">.*?</button>.*?class="sm-meter}m)
    end

    it "draws fibrous roots for every crop, growing with it" do
      html = card

      expect(html.scan('<span class="sm-planter__roots"').size).to eq(3)
      expect(html).to include('xMidYMin meet', "--growth: ")
    end

    it "draws shallower soil for railing boxes and deeper soil for a raised bed" do
      space.update!(growing_methods: %w[railing_boxes])
      expect(card).to include("sm-planter--soil-shallow")

      space.update!(growing_methods: %w[raised_bed])
      expect(card).to include("sm-planter--soil-deep")
    end

    it "shows no measurements: no ruler, no planter length" do
      expect(card).not_to include("sm-ruler", "2.5 m", " m planter")
    end

    it "draws each crop's family inline, so the plants can sway" do
      expect(card).to include("garden-plant-svg", 'class="garden-fruit"')
      expect(card.scan("sm-plant__button").size).to eq(3)
    end
  end

  context "with more crops" do
    before do
      %w[Cherry\ Tomato Basil Rocket Lettuce Carrot].each { |name| plant(name) }
    end

    it "shows the whole balcony in 3D at its real size, a box and a label per crop" do
      expect(card).to include("Your mini balcony", "sm-iso", "Carrot", "30 days to go")
      expect(card.scan('class="sm-iso__spot').size).to eq(5)
      expect(card).not_to include("2.5 m", "1.6 m")
    end

    # Like the planter: the growth meter (an upright bar with the % on top) beside the plants, and the name and
    # days to go under its box
    it "gives each crop the planter's growth meter beside its plants and its name under its box" do
      balcony = card[%r{<figure class="sm-live-garden__figure sm-live-garden__wide-only">.*?</figure>}m]

      expect(balcony.scan('class="sm-iso__stand"').size).to eq(5)
      expect(balcony.scan('class="sm-meter"').size).to eq(5)
      expect(balcony).to match(%r{sm-iso__stand.*?sm-plant__button.*?<span class="sm-meter__value">\d+%</span>}m)
      expect(balcony.scan('class="sm-iso__name').size).to eq(5)
      name_label = %r{sm-iso__name"[^>]*top: [\d.]+%.*?<strong>Carrot</strong>\s*<span>30 days to go</span>}m
      expect(balcony).to match(name_label)
      expect(balcony).not_to include("sm-iso__label", "sm-progress", "sm-iso__percent")
    end

    it "shows a ready crop's meter in orange, with Pick me! like the planter" do
      Planting.joins(:crop).find_by(crops: { name: "Basil" }).update!(stage: "harvesting")

      balcony = card[%r{<figure class="sm-live-garden__figure sm-live-garden__wide-only">.*?</figure>}m]

      expect(balcony).to include("sm-meter sm-meter--ready", "Pick me!", "Harvest-ready")
    end

    # The 3D balcony is too small on a phone: the CSS shows this planter there instead
    it "also draws the planter for phones" do
      expect(card).to include("sm-live-garden__phone-only", "sm-live-garden__wide-only", "sm-planter--crowded")
      expect(card.scan("sm-plant__button").size).to eq(10) # 5 plants in each drawing
    end
  end

  it "warns with a red ! above a plant that has a missed task, which opens that task" do
    basil = plant("Basil")
    task = create(:task, plan: plan, planting: basil, title: "Pinch out the tips", due_on: Date.today - 2)

    expect(card).to include("sm-plant__alert", task_path(task), "Missed: Pinch out the tips")
  end

  it "has no warning when every task is on time" do
    basil = plant("Basil")
    create(:task, plan: plan, planting: basil, due_on: Date.today + 1)

    expect(card).not_to include("sm-plant__alert")
  end

  it "says Pick me! with a basket when a crop is ready" do
    plant("Basil", stage: "harvesting", stage_chosen: true)

    expect(card).to include("Pick me!", "sm-meter--ready")
  end

  it "takes the Pick me! away once the ready crop is picked, and shows it as just picked" do
    basil = plant("Basil", stage: "harvesting", stage_chosen: true)
    create(:harvest, planting: basil, harvested_on: Date.today)

    html = card
    expect(html).not_to include("Pick me!", "sm-meter--ready")
    expect(html).to include("sm-plant--picked", "Just picked")
  end

  it "opens a little card with the plant's needs and a link to its page" do
    basil = plant("Basil")

    expect(card).to include("popovertarget=\"live-garden-#{space.id}-planter-plant-#{basil.id}\"", "popover",
                            "Water", "Sun", "Feeding", "Temperature", planting_path(basil))
  end

  # The sun warning moved here from the space's folding details
  it "warns with a pill when the space gets too little sun for some crops, and on that plant's Sun row" do
    space.update!(sun_hours_per_day: 3)
    plant("Basil", sun_hours_min: 6)

    expect(card).to include("Low sun", "for some crops", "sm-pill--warn", "More than your space gets")
  end

  it "has no sun warning when the space gets enough sun" do
    space.update!(sun_hours_per_day: 8)
    plant("Basil", sun_hours_min: 6)

    expect(card).not_to include("Low sun", "More than your space gets")
  end

  it "leaves finished crops out" do
    plant("Basil")
    plant("Kale", stage: "done")

    expect(card).to include("Basil")
    expect(card).not_to include("Kale")
  end

  it "shows an empty planter with a button to add the first crop" do
    html = card

    expect(html).to include("sm-live-garden__empty", "Add your first crop", space_planning_chats_path(space))
    expect(html).not_to include("sm-plant__button")
  end

  it "paints the sky with the weather there, at night with the moon" do
    plant("Basil")
    allow(WeatherNow).to receive(:new).and_return(instance_double(WeatherNow, call: { icon: :rain, day: false }))

    expect(card).to include("sm-live-garden--rain", "sm-live-garden--night", "sm-sky__moon", "sm-sky__drop")
  end

  # The same WeatherNow answer as the weather pill in the top bar ("Cloudy · 100% rain")
  def weather(**answer)
    allow(WeatherNow).to receive(:new)
      .and_return(instance_double(WeatherNow, call: { day: true, rain_chance: 0, condition: "Cloudy" }.merge(answer)))
  end

  it "rains when the chance of rain is 100%, like the weather pill says" do
    plant("Basil")
    weather(icon: :cloud, rain_chance: 100)

    expect(card).to include("sm-live-garden--rain", "sm-sky__drop")
    expect(card).not_to include("sm-sky__sun")
  end

  it "shows the sun on a clear day" do
    plant("Basil")
    weather(icon: :sun, condition: "Clear")

    expect(card).to include("sm-live-garden--sun", "sm-sky__sun")
    expect(card).not_to include("sm-sky__drop")
  end

  it "is a plain sunny day when the weather can't be reached" do
    plant("Basil")

    expect(card).to include("sm-live-garden--sun", "sm-sky__sun")
    expect(card).not_to include("sm-live-garden--night")
  end

  # It's called a space everywhere in the app, so the button and the dialog say "space", not "garden"
  describe "Edit space" do
    it "opens a quick form for the length, width and what the plants grow in" do
      html = card

      expect(html).to include("Edit space", "Save space", "<dialog", 'data-controller="modal"', space_path(space),
                              "space[length_m]", "space[width_m]", "space[growing_methods][]")
    end

    # Everything the space's details showed and its pencil could edit: what it is, where, facing, sun and soil
    it "also edits the kind of space, the city, which way it faces, the sun hours and the soil depth" do
      space.update!(sun_hours_per_day: 6.5)

      html = card

      expect(html).to include("space[kind]", "space[city]", "space[latitude]", "space[orientation]",
                              "space[sun_hours_per_day]", 'value="6.5"', "space[soil_depth]")
      # One city drop list per dialog (My Space has a card per space)
      expect(html).to include(%(id="garden-#{space.id}-city-options"))
    end

    it "saves the space's description, sun and soil" do
      patch space_path(space), params: { space: { kind: "terrace", orientation: "south", city: "Lisbon",
                                                  latitude: "38.7", longitude: "-9.1", sun_hours_per_day: "7",
                                                  soil_depth: "deep" } }

      expect(space.reload).to have_attributes(kind: "terrace", orientation: "south", city: "Lisbon",
                                              sun_hours_per_day: 7, soil_depth: "deep")
    end

    it "links to changing the crops in the plan" do
      plant("Basil")
      chat = create(:chat, user: user, kind: "planning", space: space, plan: plan)

      expect(card).to include("Add or remove crops", chat_path(chat))
    end

    it "saves the new size, which also sets the area" do
      patch space_path(space), params: { space: { length_m: "3", width_m: "1.5", growing_methods: ["", "pots"] } }

      expect(response).to redirect_to(space_path(space))
      expect(space.reload).to have_attributes(length_m: 3, width_m: 1.5, area_m2: 4.5, growing_methods: ["pots"])
    end
  end
end
