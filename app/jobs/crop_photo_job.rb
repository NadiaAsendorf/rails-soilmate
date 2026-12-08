# Makes the AI photo of a crop the AI just added (see CropCreator), in the background:
# an image takes 10–30 seconds, too long to keep the gardener waiting.
class CropPhotoJob < ApplicationJob
  queue_as :default

  def perform(crop_id)
    crop = Crop.find_by(id: crop_id)
    CropPhotoPainter.new(crop).call if crop
  end
end
