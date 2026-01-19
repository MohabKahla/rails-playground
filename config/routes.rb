Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Root path
  root "demos#index"

  # Chat Agent routes
  resources :chats, only: [:index, :new, :create, :show] do
    member do
      post :send_message
      delete :clear_logs
    end
  end

  # Demo scenario routes
  resources :demos, only: [:index, :show] do
    collection do
      post :basic_create
      post :basic_update
      post :basic_destroy
      post :after_commit_variants
      post :transaction_create
      post :transaction_create_and_update
      post :rollback_scenario
      post :nested_transaction
      post :validation_failure
    end
  end

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  get "up" => "rails/health#show", as: :rails_health_check
end
