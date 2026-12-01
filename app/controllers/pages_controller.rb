class PagesController < ApplicationController
  skip_before_action :authenticate_user!, only: %i[home styleguide]

  def home
  end

  # Design-system reference page, routed in development only.
  def styleguide
  end
end
