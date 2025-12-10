Rails.application.routes.draw do
  # API routes
  namespace :api do
    namespace :v1 do
      # Authentication routes
      get 'auth/current', to: 'auth#current'
      post 'auth/logout', to: 'auth#logout'
    end
  end

  # OmniAuth routes
  get 'auth/:provider/callback', to: 'omniauth_callbacks#create'
  get 'auth/failure', to: 'sessions#failure'
  post 'auth/:provider/callback', to: 'omniauth_callbacks#create'

  # Session management routes
  get '/login', to: 'sessions#new'
  post '/logout', to: 'sessions#destroy'
  get '/logout', to: 'sessions#destroy'
  root 'sessions#new'

  # Health check route
  get 'up' => 'rails/health#show', as: :rails_health_check
end