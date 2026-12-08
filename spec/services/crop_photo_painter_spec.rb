require "rails_helper"

RSpec.describe CropPhotoPainter do
  let(:crop) { create(:crop, :from_ai, name: "Malabar Spinach") }
  # A tiny fake PNG instead of a real AI image (specs never call the AI)
  let(:image) { instance_double(RubyLLM::Image, to_blob: "fake png bytes", mime_type: "image/png") }

  it "asks the AI for a photo of the crop and attaches it" do
    allow(RubyLLM).to receive(:paint).and_return(image)

    expect(described_class.new(crop).call).to be(true)

    expect(RubyLLM).to have_received(:paint).with(a_string_including("Malabar Spinach"),
                                                  hash_including(size: "1024x1024"))
    expect(crop.reload.photo).to be_attached
    expect(crop.photo.filename.to_s).to eq("malabar-spinach.png")
  end

  it "keeps the crop without a photo when the AI is not available" do
    expect(described_class.new(crop).call).to be(false) # spec/support/ai.rb makes RubyLLM.paint fail

    expect(crop.reload.photo).not_to be_attached
  end

  it "doesn't paint a crop that already has a photo" do
    allow(RubyLLM).to receive(:paint).and_return(image)
    crop.photo.attach(io: StringIO.new("old"), filename: "old.png", content_type: "image/png")

    described_class.new(crop).call

    expect(RubyLLM).not_to have_received(:paint)
  end
end
