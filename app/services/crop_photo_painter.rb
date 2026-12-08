# Asks the AI to paint a photo of a crop and saves it on the crop (Active Storage).
# Used for crops the AI added; catalog crops have their photos in app/assets/images/crops/.
#
#   CropPhotoPainter.new(crop).call # => true when the crop got a photo
#
# The image costs money on the same OpenAI account as the chat (OPENAI_API_KEY), so each crop
# is painted once. AI_IMAGE_MODEL in .env picks the model (default "dall-e-3").
# Without AI the crop keeps the forest photo (see ScreensHelper#crop_photo).
class CropPhotoPainter
  def initialize(crop)
    @crop = crop
  end

  def call
    return false if @crop.photo.attached?

    image = RubyLLM.paint(prompt, model: ENV.fetch("AI_IMAGE_MODEL", "dall-e-3"), size: "1024x1024")
    @crop.photo.attach(io: StringIO.new(image.to_blob), filename: "#{@crop.name.parameterize}.png",
                       content_type: image.mime_type.presence || "image/png")
    true
  rescue RubyLLM::Error, RubyLLM::ConfigurationError, RubyLLM::ModelNotFoundError => e
    Rails.logger.warn("CropPhotoPainter: no photo for #{@crop.name} (#{e.class}: #{e.message})")
    false
  end

  private

  # Looks like the catalog photos: a real plant, close up, in natural light, no text
  def prompt
    "A realistic close-up photo of #{@crop.name} plants growing in a pot on a sunny balcony, " \
      "ready to harvest, natural daylight, fresh green leaves, shallow depth of field. No text, no people."
  end
end
