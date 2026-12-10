require "rails_helper"

# The browser tab icon is Soilmate's logo mark (the lime circle with the sprout, top left), not Rails' red dot
RSpec.describe "Favicon", type: :request do
  it "links the logo mark as the tab icon and the home-screen icon" do
    get root_path

    expect(response.body).to include('<link rel="icon" href="/icon.svg" type="image/svg+xml">',
                                     '<link rel="icon" href="/favicon.ico" sizes="32x32">',
                                     '<link rel="apple-touch-icon" href="/icon.png">')
  end

  it "draws the sprout on the lime circle" do
    svg = Rails.public_path.join("icon.svg").read

    expect(svg).to include("#B9F26B", "#13241A", "M256 362.7V256")
    expect(svg).not_to include('fill="red"')
    expect(Rails.public_path.join("favicon.ico")).to exist
  end
end
