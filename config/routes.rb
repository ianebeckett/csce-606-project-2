Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  root "problems#index"
  # Display coding problems that are due for review
  get "reviews", to: "review_schedules#index", as: :reviews
  get "due-reviews", to: "review_schedules#due", as: :due_reviews

  # Save a student's performance rating after practice
  patch "practice_sessions/:id/rate",
        to: "practice_session_ratings#update",
        as: :rate_practice_session


  resource :session, only: [ :new, :create, :destroy ]
  resource :registration, only: [ :new, :create ]
  resource :account, only: [ :show, :update ] do
    # User-study switch: open every topic regardless of prerequisites
    patch :problem_access
    # Choose which persona the Socratic coach speaks as
    patch :coach
  end
  resources :problems, only: [ :index, :show ] do
    post :format_code, on: :member
    resources :attempts, only: :create
    resource :restart, only: :create, controller: "problem_restarts"
    resources :coaching_messages, only: :create
    resource :interview, only: :show
    resources :interview_messages, only: :create
  end
  resources :attempts, only: [ :index, :show ] do
    resource :code_review, only: [ :show, :create ]
  end
  resources :history, only: [ :index, :show ]
end
