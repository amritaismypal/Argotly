Rottenpotatoes::Application.routes.draw do
  resources :users
  resources :my_personal_dicts
  # Add new routes here
  get '/users/:user_id/languages/:language', to: 'my_personal_dicts#index', as: 'user_language'
end
