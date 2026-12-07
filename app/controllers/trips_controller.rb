# Away mode, from the Profile page: the travel dates (PATCH /trip) and "I'm back" (DELETE /trip).
# AwayTasks adds or removes the get-ready and welcome-back tasks; tasks during the trip are paused.
class TripsController < ApplicationController
  def update
    user = current_user
    authorize user

    if user.update(trip_params)
      AwayTasks.new(user).call
      redirect_to profile_path, notice: "Have a good trip! Your tasks are paused while you're away.",
                                status: :see_other
    else
      redirect_to profile_path, alert: user.errors.full_messages.to_sentence, status: :see_other
    end
  end

  def destroy
    user = current_user
    authorize user, :update?

    user.update!(away_from: nil, away_until: nil)
    AwayTasks.new(user).call
    redirect_to today_path, notice: "Welcome back!", status: :see_other
  end

  private

  def trip_params
    params.require(:user).permit(:away_from, :away_until)
  end
end
