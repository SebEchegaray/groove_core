Rails.application.routes.draw do
  root "home#index"

  get "login", to: "sessions#new"
  post "login", to: "sessions#create"

  namespace :admin do
    get "dashboard", to: "dashboard#index"
  end

  resources :past_events, only: :index
  resources :events, only: [:index, :show, :new, :create]
  resources :showcases, only: [:new, :create]
end
