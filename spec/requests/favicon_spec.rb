require "rails_helper"

# The browser tab icon is Soilmate's logo mark (the lime circle with the sprout, top left), not Rails' red dot
RSpec.describe "Favicon", type: :request do
  it "links the logo mark as the tab icon and the home-screen icon" do
    get root_path

    # ?v= makes browsers that cached the old icon (public files are kept a year) fetch the new one
    expect(response.body).to include('<link rel="icon" href="/icon.svg?v=2" type="image/svg+xml">',
                                     '<link rel="icon" href="/favicon.ico?v=2" sizes="32x32">',
                                     '<link rel="apple-touch-icon" href="/icon.png?v=2">')
  end

  it "draws the sprout on the lime circle" do
    svg = Rails.public_path.join("icon.svg").read

    expect(svg).to include("#B9F26B", "#13241A", "M256 362.7V256")
    expect(svg).not_to include('fill="red"')
    expect(Rails.public_path.join("favicon.ico")).to exist
  end
end
