class PagesController < ApplicationController
  skip_before_action :authenticate_user!, only: %i[home signed_out styleguide]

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

  # Shown right after logging out (see ApplicationController#after_sign_out_path_for)
  def signed_out
    return redirect_to(today_path) if user_signed_in?

    # The page itself says "You're signed out", so Devise's toast would repeat it
    flash.delete(:notice)
  end

  # Design-system reference page, routed in development only.
  def styleguide
  end
end
