require "sidekiq/web"
require "sidekiq/cron/web"

Rails.application.routes.draw do
  mount Sidekiq::Web => "/sidekiq"
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"
  namespace :api do
    namespace :v1 do
      resources :books, only: [:index, :show, :create, :destroy]
      resources :borrowings, only: [:create] do
        collection do
          post :return_book
        end
      end
    end
  end
end
