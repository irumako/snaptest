Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  resource :session, only: %i[new create destroy]
  resource :dashboard, only: :show
  resources :tests, controller: "tests" do
    resources :questions, except: %i[index show]
  end
  resources :school_classes do
    member do
      get :statistics
    end
  end
  resources :test_sessions, only: %i[index new create show] do
    member do
      get :host
      get :results
      patch :start
      patch :next_question
      patch :finish
    end
  end
  resource :session_answer, only: :create
  get "join/:token", to: "joins#show", as: :join
  post "join/:token", to: "joins#create"

  root "dashboard#show"
end
