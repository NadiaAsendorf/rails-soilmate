# Decides whether a crop can be planted now, wherever the gardener lives.
#
#   GrowingSeason.new(latitude: space.latitude, date: Date.today).plantable?(crop)
#
# Crop planting windows (sow_from_month..sow_to_month: sowing or planting out
# young plants) are stored for the NORTHERN hemisphere outside the tropics.
# - Northern hemisphere: use the window as it is (Berlin).
# - Southern hemisphere: seasons are flipped, so shift by six months
#   (December in Buenos Aires is like June in Berlin).
# - Tropics (close to the equator): there is no cold season, so the month
#   doesn't limit planting. Heat and rain do, which the AI takes into account.
# - A crop with LOCAL months for the space's region (CropRegion, e.g. crops the AI added)
#   uses those months as they are: they are already right for that place.
#
#   GrowingSeason.new(latitude: space.latitude, date: Date.today, region: space.region)
class GrowingSeason
  TROPICS_LATITUDE = 23.5 # the tropics of Cancer and Capricorn, roughly
  SEASONS = %w[winter winter spring spring spring summer summer summer autumn autumn autumn winter].freeze

  def initialize(latitude:, date: Date.today, region: nil)
    @latitude = latitude&.to_f
    @date = date
    @region = region
  end

  def tropical?
    @latitude.present? && @latitude.abs < TROPICS_LATITUDE
  end

  def southern?
    @latitude.present? && @latitude.negative?
  end

  def plantable?(crop)
    local = crop.growing_in(@region)
    return local_plantable?(local) if local
    return true if tropical?

    from = crop.sow_from_month
    to = crop.sow_to_month
    return true if from.nil? || to.nil?

    in_window?(northern_month, from, to)
  end

  # Nights are too cold outside for tender crops: November to March in the north (six months later
  # in the south), never in the tropics. Used for the "grow it indoors for now" hint (IndoorAdvice).
  COLD_MONTHS = [11, 12, 1, 2, 3].freeze

  def cold?
    !tropical? && northern_month.in?(COLD_MONTHS)
  end

  # When the crop can be planted where the gardener lives, e.g. "Mar–Jun" (southern hemisphere:
  # six months later). nil for any-time crops.
  def window_text(crop)
    local = crop.growing_in(@region)
    return local_window_text(local) if local

    from = crop.sow_from_month
    to = crop.sow_to_month
    return nil if from.nil? || to.nil?

    [from, to].map { |month| Date::ABBR_MONTHNAMES[local_month(month)] }.join("–")
  end

  # Plain text for AI prompts, e.g. "southern hemisphere, it is summer there now"
  def description
    return "tropical climate (close to the equator): no cold season, heat and rain matter more" if tropical?

    hemisphere = southern? ? "southern hemisphere" : "northern hemisphere"
    "#{hemisphere}, it is #{SEASONS[northern_month - 1]} there now"
  end

  private

  # --- Local months (CropRegion): already right for the region, used as they are ---

  def local_plantable?(local)
    return true if local.sow_from_month.nil? || local.sow_to_month.nil? # any time there

    in_window?(@date.month, local.sow_from_month, local.sow_to_month)
  end

  # "Sep–Nov", or nil when it can be planted any time there
  def local_window_text(local)
    return nil if local.sow_from_month.nil? || local.sow_to_month.nil?

    [local.sow_from_month, local.sow_to_month].map { |month| Date::ABBR_MONTHNAMES[month] }.join("–")
  end

  # The month as it would be in the northern hemisphere: June stays June in
  # Berlin, but December in Buenos Aires counts as June.
  def northern_month
    southern? ? ((@date.month + 5) % 12) + 1 : @date.month
  end

  # A northern-hemisphere month as it is locally: June in Berlin is December in Buenos Aires
  def local_month(month)
    southern? ? ((month + 5) % 12) + 1 : month
  end

  def in_window?(month, from, to)
    if from <= to
      month.between?(from, to)
    else
      month >= from || month <= to # the window runs over New Year, e.g. October to March
    end
  end
end
