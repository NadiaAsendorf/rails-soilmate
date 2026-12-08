require "rails_helper"

RSpec.describe CropPhotoJob do
  it "paints the crop's photo" do
    crop = create(:crop, :from_ai)
    painter = instance_double(CropPhotoPainter, call: true)
    allow(CropPhotoPainter).to receive(:new).and_return(painter)

    described_class.perform_now(crop.id)

    expect(CropPhotoPainter).to have_received(:new).with(crop)
  end

  it "does nothing when the crop was deleted in the meantime" do
    expect { described_class.perform_now(0) }.not_to raise_error
  end
end
