Rottenpotatoes::Application.routes.draw do
  resources :movies
  resources :users
  resources :my_personal_dicts
  # Add new routes here
  get '/users/:user_id/languages/:language_id', to: 'my_personal_dicts#index', as: 'user_language'

  post '/translate/:post_id', to: 'lang_translations#translate', as: 'translate_post'
  post '/translate/:post_id/to_target', to: 'lang_translations#translate_to_target', as: 'translate_post_to_target'
  get '/available-languages', to: 'languages#available', as: 'available_languages'

  #  #new for argotly (feed)
  get "/feed", to: "posts#feed", as: :feed
  get "/users/:user_id/posts", to: "posts#user", as: :user_posts
  get "/users/:user_id/dictionary", to: "my_personal_dicts#user", as: :user_dictionary

  root to: "posts#feed"
  #root to: redirect('/movies')

  # routes for oauth2 flow
  get '/auth/:provider/callback', to: 'sessions#create'
  get '/auth/failure', to: redirect('/')

  # logout route to clear session
  get '/logout', to: 'sessions#destroy', as: :logout

  # Profile page
  get '/profile', to: 'users#profile', as: :profile

  # Development-only: quick sign in for testing
  get '/dev_login', to: 'application#dev_login' if Rails.env.development?

  # Test-only: set session for cucumber tests
  get '/test_set_session', to: 'application#test_set_session' if Rails.env.test?

  # CRUD routes for posts
  resources :posts

  # News articles and comments
  resources :news_articles, only: [:index, :show] do
    resources :news_comments, only: [:create, :update, :destroy]
  end

  # match '/auth/:provider', to: proc { [200, {}, ["OmniAuth hit"]] }, via: [:get, :post]

  patch '/profile', to: 'users#update', as: :update_profile

  # testing available languages
  get 'languages/available', to: 'languages#available'

end
