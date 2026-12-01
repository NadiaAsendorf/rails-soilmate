class ApplicationController < ActionController::Base
  before_action :authenticate_user!

  # Pundit: every action must call `authorize` (and index actions `policy_scope`),
  # otherwise the request fails loudly in development and tests.
  include Pundit::Authorization

  after_action :verify_authorized, except: :index, unless: :skip_pundit?
  after_action :verify_policy_scoped, only: :index, unless: :skip_pundit?

  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  private

  # Devise pages (sign up, log in) and static pages need no authorization
  def skip_pundit?
    devise_controller? || params[:controller] =~ /(^(rails_)?admin)|(^pages$)/
  end

  def user_not_authorized
    flash[:alert] = "You are not allowed to do that."
    redirect_to(root_path)
  end
end
