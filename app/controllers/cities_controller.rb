# GET /cities?q=Lisb: city suggestions for the City field (see city_search_controller.js).
# Answers with JSON; the search itself happens in the CitySearch service.
class CitiesController < ApplicationController
  def index
    # There are no records of ours to protect here (the cities come from an outside API),
    # so we tell Pundit this action needs no policy scope.
    skip_policy_scope

    render json: CitySearch.new(params[:q]).call
  end
end
