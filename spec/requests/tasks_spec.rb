require "rails_helper"

# A task's own page: its steps and one big button to tick it done (or not)
RSpec.describe "Tasks", type: :request do
  let(:user) { create(:user) }
  let(:plan) { create(:plan, space: create(:space, user: user)) }

  before { sign_in user }

  it "plays the tick's celebration on Mark as done, like the task cards" do
    task = create(:task, plan: plan, title: "Water the basil")

    get task_path(task)

    button = response.body[%r{<form[^>]*action="#{task_path(task)}".*?</form>}m]
    expect(button).to include('data-controller="task-done"', "Mark as done", "sm-btn--pop")
    expect(response.body).not_to include("sm-task-page__done")
  end

  # Clicking Mark as done reloads the same page: it has to look clearly different
  it "shows a green Done note and a quiet Mark as not done once ticked" do
    task = create(:task, plan: plan, title: "Water the basil", status: "done")

    get task_path(task)

    expect(response.body).to include("sm-task-page__done", "Done!")
    button = response.body[%r{<form[^>]*action="#{task_path(task)}".*?</form>}m]
    expect(button).to include("Mark as not done", "sm-btn--soft")
    expect(button).not_to include("task-done")
  end

  it "goes back to the task's page after ticking it there" do
    task = create(:task, plan: plan)

    patch task_path(task), params: { task: { status: "done" } }, headers: { "HTTP_REFERER" => task_url(task) }

    expect(response).to redirect_to(task_url(task))
    expect(task.reload).to be_done
  end
end
