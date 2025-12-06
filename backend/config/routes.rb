Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      post 'signup', to: 'users#create'
      post 'login', to: 'sessions#create'
      get 'current_user', to: 'sessions#show'
      get "user_dashboard", to: "dashboard#user_dashboard"


      get 'recommendations/destinations', to: 'recommendations#destinations'
      get 'recommendations/hotels', to: 'recommendations#hotels'
      get 'recommendations/restaurants', to: 'recommendations#restaurants'
      get 'recommendations/activities', to: 'recommendations#activities'

      
      resources :destinations
      resources :hotels
      resources :restaurants
      resources :attractions
      resources :itineraries, only: [:create, :show]
      resources :users, only: [:create] do
        get 'profile', to: 'users#profile' , on: :member
      end
      resources :itineraries
      resources :user_interactions, only: [:create]

    
      # User search endpoints
      get 'search/destinations', to: 'search#destinations'
      get 'search/hotels', to: 'search#hotels'
      get 'search/restaurants', to: 'search#restaurants'
      get 'search/attractions', to: 'search#attractions'
      post 'recommendations', to: 'recommendations#index'
      get 'itineraries/:id/dashboard', to: 'dashboard#show'
      post 'chat', to: 'chat#create'

      resources :itineraries do
        resources :itinerary_items, only: [:create, :update, :destroy]
      end
    end
  end
end
