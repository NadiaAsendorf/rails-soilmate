class PagesController < ApplicationController
  skip_before_action :authenticate_user!, only: %i[home signed_out styleguide]

  def home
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
