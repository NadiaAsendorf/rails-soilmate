class ApplicationController < ActionController::Base
  before_action :authenticate_user!

  # Pundit: every action must call `authorize` (and index actions `policy_scope`),
  # otherwise the request fails loudly in development and tests.
  include Pundit::Authorization

  # We use `if: :index_action?` instead of `only: :index`, because Rails raises
  # an error when a controller (e.g. PagesController) has no index action.
  after_action :verify_authorized, unless: :index_action?, if: :pundit_needed?
  after_action :verify_policy_scoped, if: %i[index_action? pundit_needed?]

  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  private

  # Devise pages (sign up, log in) and static pages need no authorization
  def pundit_needed?
    !(devise_controller? || params[:controller] =~ /(^(rails_)?admin)|(^pages$)/)
  end

  def index_action?
    action_name == "index"
  end

  def user_not_authorized
    flash[:alert] = "You are not allowed to do that."
    redirect_to(root_path)
  end
end
