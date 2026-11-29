Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  root "dashboard#show"

  resources :properties, only: %i[index show]
  resources :bookings, only: %i[index show new create] do
    patch :transition, on: :member
  end

  namespace :api do
    namespace :v1 do
      get "availability", to: "availability#index"
      resources :bookings, only: %i[show create], param: :reference do
        delete :cancel, on: :member
      end
    end
  end
end
