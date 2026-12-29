Rails.application.routes.draw do
  get "referrals", to: "referrals#index"
  get "referrals/:referral_id", to: "referrals#new"

  resources :devlogs, only: %i[create update destroy]
  resources :guides, only: %i[index show] do
    patch :progress, on: :member
  end
  resources :projects, only: %i[index show new create edit update destroy] do
    post :ship, on: :member
    get  :new_ship, on: :member
  end

  get "dashboard", to: "dashboard#index", as: :dashboard
  root "home#index", as: :home

  mount MissionControl::Jobs::Engine, at: "/jobs"

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Hack Club OAuth
  match "/hackclub", to: "sessions#start", via: %i[get post], as: :hack_club_auth
  get "/hackclub/callback", to: "sessions#create", as: :hack_club_auth_callback
  get "/failure", to: "sessions#failure"

  get "setup/hackatime", to: "setup#hackatime", as: :setup
  post "setup/hackatime/connect", to: "setup#hackatime_start", as: :hackatime_auth
  get "hackatime/callback", to: "setup#hackatime_callback", as: :hackatime_auth_callback

  match "/logout", to: "sessions#destroy", via: %i[post delete], as: :logout
end
