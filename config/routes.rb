Rottenpotatoes::Application.routes.draw do
  resources :movies
  resources :users
  resources :my_personal_dicts
  # Add new routes here
  get '/users/:user_id/languages/:language_id', to: 'my_personal_dicts#index', as: 'user_language'
<<<<<<< HEAD

  post '/translate/:post_id', to: 'lang_translations#translate', as: 'translate_post'
=======
>>>>>>> 5ed2fb0 (Set up Posts DB and logic -> currently there is a timezone issue where the dates of posts are showing one day after when they were actually created)

  post '/translate/:id', to: 'translations#translate', as: 'translate_post'

  #  #new for argotly (feed)
  get "/feed", to: "posts#feed", as: :feed

  root to: "posts#feed"
  #root to: redirect('/movies')

  # routes for oauth2 flow
  get '/auth/:provider/callback', to: 'sessions#create'
  get '/auth/failure', to: redirect('/')

  # logout route to clear session
  get '/logout', to: 'sessions#destroy', as: :logout

  # match '/auth/:provider', to: proc { [200, {}, ["OmniAuth hit"]] }, via: [:get, :post]



end
