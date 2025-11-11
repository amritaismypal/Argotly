Rottenpotatoes::Application.routes.draw do
  resources :movies
  resources :users
  resources :my_personal_dicts
  # Add new routes here
  get '/users/:user_id/languages/:language', to: 'my_personal_dicts#index', as: 'user_language'

  #  #new for argotly (feed)
  get "/feed", to: "users#feed", as: :feed
  # new for argotly personal feed
  get "/users/:id/posts", to: "users#posts", as: :user_posts

  root to: "users#feed"
  #root to: redirect('/movies')

  # routes for oauth2 flow
  get '/auth/:provider/callback', to: 'sessions#create'
  get '/auth/failure', to: redirect('/')

  # logout route to clear session
  get '/logout', to: 'sessions#destroy', as: :logout

  # match '/auth/:provider', to: proc { [200, {}, ["OmniAuth hit"]] }, via: [:get, :post]



end
