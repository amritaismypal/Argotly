Rottenpotatoes::Application.routes.draw do
  resources :movies
  resources :users
  resources :my_personal_dicts
  # Add new routes here
  get '/users/:user_id/languages/:language_id', to: 'my_personal_dicts#index', as: 'user_language'

  post '/translate/:id', to: 'translations#translate', as: 'translate_post'

  #  #new for argotly (feed)
  get "/feed", to: "posts#feed", as: :feed
  #user personal posts:
  get "/users/:user_id/posts", to: "posts#user", as: :user_posts

  root to: "posts#feed"
  #root to: redirect('/movies')

  # routes for oauth2 flow
  get '/auth/:provider/callback', to: 'sessions#create'
  get '/auth/failure', to: redirect('/')

  # logout route to clear session
  get '/logout', to: 'sessions#destroy', as: :logout

  # match '/auth/:provider', to: proc { [200, {}, ["OmniAuth hit"]] }, via: [:get, :post]



end
