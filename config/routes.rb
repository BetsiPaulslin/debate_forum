Rails.application.routes.draw do
  get "final_votes/create"
  get "claims/create"
  get "home/index"
  get "about", to: "pages#about"
  get "guidelines", to: "pages#guidelines"
  get "terms", to: "pages#terms"
  get "privacy", to: "pages#privacy"
  get "help", to: "pages#help"

  devise_for :users

  resources :users do
    member do
      delete :remove_avatar
      get :contributor
    end
    collection do
      get :check_username
    end
  end

  # Custom path for username
  get "/u/:username", to: "users#contributor", as: :user_profile

  resources :debates, only: [ :index, :show, :new, :create ] do
    collection do
      get :search
      get :filter
    end
    resources :claims, only: [ :create, :update, :destroy ] do
      resource :discussion_vote, only: [ :create, :update, :destroy ]
      resources :replies, only: [ :create, :update, :destroy ]
    end
    member do
      post "join", to: "debate_participants#create"
      delete "leave", to: "debate_participants#destroy"
    end

    resources :final_votes, only: [ :create ]
  end

  resource "claims"

  namespace :admin do
    get "dashboard", to: "dashboard#index"
    get "dashboard/tab/:tab", to: "dashboard#tab", as: :dashboard_tab

    resources :debates, only: [ :new, :create, :edit, :show, :update, :destroy ]
    # resources :users, only: [ :index ] do
    #   member do
    #     patch :promote
    #     patch :toggle_status
    #   end
    # end

    # resources :moderation, only: [ :index ] do
    #   collection do
    #     patch :approve
    #     delete :remove
    #     patch :suspend
    #   end
    # end
  end
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "home#index"
end
