require "rails_helper"

RSpec.describe PlantingQuantity do
  def quantity_for(area_m2:, **crop_attributes)
    crop = create(:crop, **crop_attributes)
    described_class.new(build(:planting, crop: crop, area_m2: area_m2)).call
  end

  it "works out the plants from the area and the spacing, and the seeds and packets to sow them" do
    basil = quantity_for(area_m2: 0.36, name: "Basil", spacing_cm: 20, start_with: "seeds", seeds_per_packet: 300)

    expect(basil).to include(plants: 9, spacing_cm: 20, seeds: 18, packets: 1)
    expect(basil[:text]).to eq("About 9 plants, 20 cm apart. Sow 2 seeds per spot and keep the strongest: " \
                               "18 seeds, so 1 packet is plenty.")
  end

  it "sows small crops thinly, one seed per spot" do
    radish = quantity_for(area_m2: 0.25, name: "Radish", spacing_cm: 5, start_with: "seeds", seeds_per_packet: 300)

    expect(radish).to include(plants: 100, seeds: 100, packets: 1)
    expect(radish[:text]).to eq("About 100 plants. Sow 1 seed every 5 cm: 100 seeds, so 1 packet is plenty.")
  end

  it "sows microgreens thickly over the whole tray" do
    cress = quantity_for(area_m2: 0.25, name: "Cress", spacing_cm: 1, start_with: "seeds", seeds_per_packet: 2000)

    expect(cress).to include(seeds: 2500, packets: 2)
    expect(cress[:text]).to eq("Sow thickly in 2 seed trays (about 30 × 40 cm each): about 2,500 seeds, " \
                               "so 2 packets.")
  end

  it "counts young plants to buy" do
    tomato = quantity_for(area_m2: 0.5, name: "Tomato", spacing_cm: 50, start_with: "young_plants")

    expect(tomato).to include(plants: 2, packets: nil)
    expect(tomato[:text]).to eq("Buy 2 young plants and plant them 50 cm apart.")
  end

  it "counts garlic cloves and bulbs" do
    garlic = quantity_for(area_m2: 0.3, name: "Garlic", spacing_cm: 15, start_with: "cloves", seeds_per_packet: 10)

    expect(garlic[:text]).to eq("Plant 13 cloves, pointy end up, 15 cm apart: about 2 bulbs.")
  end

  it "counts seed potatoes" do
    potato = quantity_for(area_m2: 0.5, name: "Potato", spacing_cm: 30, start_with: "seed_potatoes")

    expect(potato[:text]).to eq("Plant 6 seed potatoes, 30 cm apart.")
  end

  it "counts mushroom grow kits" do
    mushrooms = quantity_for(area_m2: 0.2, name: "Oyster Mushrooms", spacing_cm: 30, start_with: "grow_kit")

    expect(mushrooms[:text]).to eq("Buy 2 grow kits and keep them somewhere shady and humid.")
  end

  # 0.12 m² at 25 cm is 1.9 spots: that's 2 plants, not 1
  it "rounds to the nearest whole plant" do
    expect(quantity_for(area_m2: 0.12, name: "Lettuce", spacing_cm: 25, start_with: "seeds",
                        seeds_per_packet: 300)[:plants]).to eq(2)
  end

  it "always plants at least one" do
    expect(quantity_for(area_m2: 0.1, name: "Courgette", spacing_cm: 80, start_with: "seeds",
                        seeds_per_packet: 10)[:plants]).to eq(1)
  end

  it "is nil when the spacing or the area is unknown" do
    expect(quantity_for(area_m2: nil, name: "Mint", spacing_cm: 30, start_with: "young_plants")).to be_nil
    expect(quantity_for(area_m2: 1, name: "Sage", spacing_cm: nil, start_with: nil)).to be_nil
  end
end
