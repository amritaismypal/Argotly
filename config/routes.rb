Rottenpotatoes::Application.routes.draw do
  resources :users
  resources :my_personal_dicts
  # Add new routes here
  get '/users/:user_id/languages/:language', to: 'my_personal_dicts#index', as: 'user_language'

  #  #new for argotly (feed)
  get "/feed", to: "movies#feed", as: :feed

  root to: "movies#feed"
  #root to: redirect('/movies')
end
