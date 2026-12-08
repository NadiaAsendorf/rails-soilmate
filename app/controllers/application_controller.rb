class ApplicationController < ActionController::Base
  before_action :authenticate_user!

  # On Devise pages (sign up, account edit), allow our extra user fields
  before_action :configure_permitted_parameters, if: :devise_controller?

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
  helper_method :current_space, :current_plan, :active_plans, :new_notifications_count, :crops_to_review

  private

  def current_space
    return nil unless user_signed_in?

    @current_space ||= current_user.spaces.find_by(id: session[:space_id]) ||
                       current_user.spaces.order(:created_at).first
  end

  def current_plan
    return nil unless current_space

    @current_plan ||= current_space.plans.active.order(created_at: :desc).first
  end

  # The active plan of each of the user's spaces (one per space), the current space first
  def active_plans
    return [] unless user_signed_in?

    @active_plans ||= current_user.plans.active.includes(:space).order("spaces.created_at")
                                  .sort_by { |plan| plan.space_id == current_space&.id ? 0 : 1 }
  end

  # Weather alerts are tasks; the bell shows a dot while one for today or later is still
  # pending in any space (an old alert is out of date, so it doesn't count)
  # How many notifications are new since the user last opened the notifications page.
  # Shown as a number on the bell in the top bar. Worked out once per request.
  # Admins count the crops waiting for review too, even without a plan.
  def new_notifications_count
    return 0 if active_plans.empty? && !current_user.admin?

    feed = NotificationFeed.new(active_plans, away: current_user.away_dates, admin: current_user.admin?)
    @new_notifications_count ||= feed.new_count(current_user.notifications_seen_at)
  end

  # Crops the AI added that wait for an admin's review: shown in a dialog to admins
  # (layouts/application). Empty for everyone else, or after "Later" until the next log in,
  # unless the admin opened it from the bell's "Admin review" notification (review_crops=1).
  def crops_to_review
    return Crop.none unless user_signed_in? && current_user.admin?
    return Crop.none if session[:crop_review_later] && params[:review_crops].blank?

    @crops_to_review ||= Crop.pending.includes(:suggested_by, crop_regions: :region).order(:created_at)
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

  # Devise only accepts email and password by default.
  # Here we also allow first_name, used for the greeting and the avatar.
  def configure_permitted_parameters
    # Fields from the sign up form (devise/registrations/new)
    devise_parameter_sanitizer.permit(:sign_up, keys: [:first_name])

    # Fields from the account edit form (devise/registrations/edit)
    devise_parameter_sanitizer.permit(:account_update, keys: [:first_name])
  end

  # Devise calls this method after log out to know where to send the user.
  # We send them to the log in page ("Welcome back"), which also links to sign up.
  def after_sign_out_path_for(_resource_or_scope)
    new_user_session_path
  end
end
