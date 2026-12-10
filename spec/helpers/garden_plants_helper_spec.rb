require "rails_helper"

RSpec.describe GardenPlantsHelper, type: :helper do
  describe "#garden_family" do
    it "draws tomato-like crops with their own fruit colour" do
      expect(helper.garden_family("Cherry Tomato")).to include(key: :tomato, svg: "tomato", fruit: :red)
      expect(helper.garden_family("Aubergine")).to include(key: :aubergine, svg: "aubergine", fruit: :purple)
      expect(helper.garden_family("Sweet Pepper")).to include(key: :pepper, fruit: :yellow)
      expect(helper.garden_family("Chilli Pepper")).to include(key: :chilli, fruit: :red)
    end

    it "groups herbs, notched and soft leaves, roots and climbers" do
      expect(helper.garden_family("Basil")[:key]).to eq(:herb)
      expect(helper.garden_family("Rocket")[:key]).to eq(:notched)
      expect(helper.garden_family("Swiss Chard")[:key]).to eq(:soft_leafy)
      expect(helper.garden_family("Carrot")).to include(key: :root, fruit: :orange)
      expect(helper.garden_family("Sugar Snap Peas")[:key]).to eq(:climbing)
    end

    it "gives woody and feathery herbs, potatoes, berry bushes, rhubarb, sweetcorn and mushrooms their own drawing" do
      expect(helper.garden_family("Rosemary")).to include(key: :woody_herb, svg: "woody-herb", height: :medium)
      expect(helper.garden_family("Dill")).to include(key: :feathery_herb, svg: "feathery-herb")
      expect(helper.garden_family("Potato (grow bag)")).to include(key: :potato, fruit: :tan)
      expect(helper.garden_family("Blueberries")).to include(key: :berry_bush, svg: "berry-bush", fruit: :blue)
      expect(helper.garden_family("Rhubarb")).to include(key: :rhubarb, fruit: :red)
      expect(helper.garden_family("Sweetcorn")).to include(key: :sweetcorn, height: :tall, fruit: :yellow)
      expect(helper.garden_family("Oyster Mushrooms")).to include(key: :mushroom, height: :short, fruit: :cream)
      expect(helper.garden_family("Garden Cress")[:key]).to eq(:sprout)
    end

    # Every crop in the catalog gets a fitting drawing: generic is only for crops added later
    it "draws every crop of db/seeds/crops.rb with its own family, never the generic plant" do
      names = Rails.root.join("db/seeds/crops.rb").read.scan(/name: "([^"]+)"/).flatten

      expect(names.size).to eq(40)
      names.each do |name|
        expect(helper.garden_family(name)[:key]).not_to eq(:generic), "#{name} falls back to the generic plant"
      end
    end

    it "draws any other crop as a generic plant" do
      expect(helper.garden_family("Dragon Fruit")).to include(key: :generic, svg: "generic")
    end

    it "draws a seedling as a small sprout" do
      expect(helper.garden_family("Cherry Tomato", seedling: true)).to include(key: :sprout, svg: "sprout")
    end

    # Every crop in the catalog (db/seeds/crops.rb) belongs to a family with a drawing
    it "has a drawing for every family" do
      GardenPlantsHelper::FAMILIES.each_value do |family|
        expect(Rails.root.join("app/assets/images/garden/#{family[:svg]}.svg")).to exist
      end
    end
  end

  describe "#garden_plant_svg" do
    it "puts the drawing in the page as SVG, so its fruit can move" do
      svg = helper.garden_plant_svg("tomato")

      expect(svg).to be_html_safe
      expect(svg).to start_with("<svg").and include('class="garden-fruit"')
    end
  end

  describe "#garden_roots_svg" do
    it "draws the same fibrous roots for every crop, inline and hung from the top so they grow downwards" do
      svg = helper.garden_roots_svg

      expect(svg).to start_with('<svg preserveAspectRatio="xMidYMin meet" ')
      expect(svg).to be_html_safe
    end
  end

  describe "#garden_needs" do
    it "lists water, sun, feeding and temperature from the crop" do
      crop = build(:crop, name: "Basil", watering: "Water when the top of the soil is dry. Never at night.",
                          sun_hours_min: 6, min_temp_c: 12, max_temp_c: 30)

      needs = helper.garden_needs(crop).index_by { |item| item[:label] }

      # Short values sit on the right; the advice sentences go under the label (fact_list's note)
      expect(needs["Water"][:note]).to eq("Water when the top of the soil is dry.")
      expect(needs["Feeding"][:note]).to be_present
      expect(needs["Sun"][:value]).to eq("6 h of direct sun")
      expect(needs["Temperature"][:value]).to eq("12–30 °C")
      expect(needs["Sun"][:note]).to be_nil
    end

    it "warns on the sun row when the space gets less sun than the crop wants" do
      sun = helper.garden_needs(build(:crop, sun_hours_min: 6), low_sun: true).find { |item| item[:label] == "Sun" }

      expect(sun).to include(note: "More than your space gets", note_variant: :warn)
    end
  end
end
