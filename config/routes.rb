Rails.application.routes.draw do
  root "home#index"
  get "about", to: "pages#about", as: :about
  get "about/:slug", to: "pages#founder", as: :founder

  get "login", to: "sessions#new"
  post "login", to: "sessions#create"

  namespace :admin do
    get "dashboard", to: "dashboard#index"
  end

  resources :past_events, only: :index
  resources :events, only: [:index, :show, :new, :create]
  # /sessions lists the SoundCloud sessions (SessionsController handles login).
  resources :sessions, only: :index, controller: "music_sessions"
  resources :guests, only: :index
  resources :showcases, only: [:new, :create]
end
