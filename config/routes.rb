Rottenpotatoes::Application.routes.draw do
  resources :movies
  resources :users
  resources :my_personal_dicts
  # Add new routes here
  get '/users/:user_id/languages/:language', to: 'my_personal_dicts#index', as: 'user_language'

  post '/translate/:id', to: 'translations#translate', as: 'translate_post'

  #  #new for argotly (feed)
  get "/feed", to: "users#feed", as: :feed

  root to: "users#feed"
  #root to: redirect('/movies')
end
