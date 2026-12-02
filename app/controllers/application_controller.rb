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

  # The space and active plan the tab-bar screens show: the space the user last
  # opened (remembered in the session), or else their first space.
  helper_method :current_space, :current_plan, :pending_alerts?

  private

  # Devise: after logging out, say goodbye instead of dropping users on the landing page
  def after_sign_out_path_for(_resource_or_scope)
    signed_out_path
  end

  def current_space
    return nil unless user_signed_in?

    @current_space ||= current_user.spaces.find_by(id: session[:space_id]) ||
                       current_user.spaces.order(:created_at).first
  end

  def current_plan
    return nil unless current_space

    @current_plan ||= current_space.plans.active.order(created_at: :desc).first
  end

  # Weather alerts are tasks; the bell shows a dot while one is still pending
  def pending_alerts?
    current_plan.present? && current_plan.tasks.weather_alert.pending.exists?
  end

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
