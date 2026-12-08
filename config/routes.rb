Rails.application.routes.draw do
  # Our own registrations controller only changes where users go after sign up (the onboarding)
  devise_for :users, controllers: { registrations: "users/registrations" }

  # Onboarding modal after sign up: /onboarding/food, /time, /household, /space and /photo
  constraints(step: /food|time|household|space|photo/) do
    get "onboarding/:step", to: "onboarding#show", as: :onboarding
    patch "onboarding/:step", to: "onboarding#update"
  end

  # City suggestions (JSON) for the City field: /cities?q=Lisb
  resources :cities, only: [:index]

  # Signed-in users land on the Today screen; visitors see the welcome page
  authenticated :user do
    root to: "today#show", as: :today
  end
  root to: "pages#home"

  # "You're signed out" page, where Devise sends users after logging out
  get "signed_out", to: "pages#signed_out"

  # Living design-system reference (Forest Glass). Development only.
  get "styleguide", to: "pages#styleguide" if Rails.env.development?

  # Personal AI context (food preferences, time, household): show is read-only, edit has the forms
  resource :profile, only: [:show, :edit, :update]
  # Away mode (set on the Profile page): PATCH saves the dates, DELETE is "I'm back"
  resource :trip, only: [:update, :destroy]

  # A plan is always created for one space, so new/create are nested
  resources :spaces do
    resources :plans, only: [:new, :create]           # quick plan (one click)
    resources :planning_chats, only: [:create]        # plan it together with Soilmate
    resource :weather_check, only: [:create]          # "Check the weather now" (the daily job does it for everyone)
  end
  # "Check the weather" at the top of My Space: checks every space with a plan
  resource :weather_check, only: [:create]
  # Approve the plan Soilmate proposed in a planning chat message
  resources :messages, only: [] do
    resource :approval, only: [:create]
  end
  # "New plan" button: pick which space to plan (must come before resources :plans)
  get "plans/new", to: "plans#pick_space", as: :new_plan
  resources :plans, only: [:index, :show, :edit, :update, :destroy]

  # Today screen ticks tasks done/skipped; show is the step-by-step guide
  resources :tasks, only: [:show, :update]

  # The bell in the top bar: weather alerts, missed tasks, crops to pick, today and the week
  resources :notifications, only: [:index]

  # Admins review the crops the AI added (dialog when they log in, components/crop_review):
  # PATCH /crop_reviews/:id with decision "approved" or "rejected"; POST /crop_reviews/later hides it
  resources :crop_reviews, only: [:update] do
    post :later, on: :collection
  end

  # One crop in a plan: growth, guidance, next tasks, harvests. update = change its stage
  resources :plantings, only: [:show, :update] do
    # "Got it" on a lesson of the growing guide: PATCH /plantings/:planting_id/lessons/:key
    resources :lessons, only: [:update], param: :key
  end

  # Log a harvest; edit/delete one from Impact's recent harvests
  resources :harvests, only: [:new, :create, :edit, :update, :destroy]
  resource :impact, only: [:show]

  # AI chat (set up with ruby_llm)
  resources :chats, only: [:index, :show, :create] do
    resources :messages, only: [:create]
  end

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  get "up" => "rails/health#show", as: :rails_health_check
end
