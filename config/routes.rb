Rottenpotatoes::Application.routes.draw do
  resources :movies
  resources :users
  # Add new routes here
  get '/users/:user_id/languages/:language', to: 'my_personal_dicts#index', as: 'user_language'

  root to: redirect('/movies')
end
