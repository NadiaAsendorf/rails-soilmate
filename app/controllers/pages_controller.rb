class PagesController < ApplicationController
  skip_before_action :authenticate_user!, only: %i[home styleguide]

  # The "Who we are" cards on the landing page
  TEAM = [
    { name: "Nadia", country: "Germany", role: "Team lead & back-end" },
    { name: "Gabin", country: "Belgium", role: "Front-end & design" },
    { name: "Priscila", country: "Brazil", role: "Back-end developer" }
  ].freeze

  # Public landing page. Signed-in users never get here: their root is Today.
  def home
    @team = TEAM
  end

  # Design-system reference page, routed in development only.
  def styleguide
  end
end
