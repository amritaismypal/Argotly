Rottenpotatoes::Application.routes.draw do
  resources :movies
  resources :users
  # Add new routes here

  #  #new for argotly (feed)
  get "/feed", to: "movies#feed", as: :feed

  root to: "movies#feed"
  #root to: redirect('/movies')
end
