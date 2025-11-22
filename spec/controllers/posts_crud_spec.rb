require "rails_helper"

RSpec.describe "Posts CRUD functionality", type: :controller do
  controller(PostsController) do
    # the controller is already defined, so we're just testing it
  end

  let(:user) { User.create!(name: "Test User", email: "test@example.com") }
  let(:other_user) { User.create!(name: "Other User", email: "other@example.com") }
  let(:english) { Language.create!(name: "English", code: "EN") }
  let(:spanish) { Language.create!(name: "Spanish", code: "ES") }
  
  let!(:user_post) do
    Post.create!(
      content: "My test post",
      user: user,
      language: english
    )
  end
  
  let!(:other_post) do
    Post.create!(
      content: "Someone else's post",
      user: other_user,
      language: spanish
    )
  end

  # this function helps to simulate user login
  def login_as(user)
    session[:user_id] = user.id
    session[:user_name] = user.name
    session[:user_email] = user.email
  end

  describe "Home Feed (Read-Only)" do
    context "when not logged in" do
      it "displays all posts" do
        get :index
        expect(response).to be_successful
        expect(assigns(:posts)).to include(user_post, other_post)
      end

      it "renders posts without edit/delete controls" do
        get :index
        expect(response.body).not_to include('edit-post-btn')
        expect(response.body).not_to include('delete-post-btn')
      end
    end

    context "when logged in" do
      before { login_as(user) }

      it "displays all posts including own posts" do
        get :index
        expect(response).to be_successful
        expect(assigns(:posts)).to include(user_post, other_post)
      end

      it "renders the index template" do
        get :index
        expect(response).to render_template(:index)
      end
    end
  end

  describe "Creating Posts" do
    context "when not logged in" do
      it "redirects to root with alert when trying to create" do
        post :create, params: { post: { content: "New post", language_id: english.id } }
        expect(response).to redirect_to(root_path)
        expect(flash[:alert]).to eq('You must be logged in to access this page.')
      end
    end

    context "when logged in" do
      before { login_as(user) }

      it "creates a new post with valid params" do
        expect {
          post :create, params: { post: { content: "Brand new post", language_id: english.id } }
        }.to change(Post, :count).by(1)
        
        new_post = Post.last
        expect(new_post.content).to eq("Brand new post")
        expect(new_post.user).to eq(user)
        expect(new_post.language).to eq(english)
      end

      it "returns JSON with success and post HTML when format is JSON" do
        post :create, 
             params: { post: { content: "AJAX post", language_id: spanish.id } },
             format: :json
        
        expect(response).to be_successful
        json = JSON.parse(response.body)
        expect(json['success']).to be true
        expect(json).to have_key('post_html')
        
        # verify the newly created post
        new_post = Post.last
        expect(new_post.content).to eq("AJAX post")
        expect(new_post.user).to eq(user)
      end

      it "returns error when content is missing" do
        post :create,
             params: { post: { content: "", language_id: english.id } },
             format: :json
        
        expect(response).to have_http_status(:unprocessable_entity)
        json = JSON.parse(response.body)
        expect(json['success']).to be false
        expect(json['error']).to include("Content")
      end
    end
  end

  describe "Updating Posts" do
    context "when not logged in" do
      it "redirects to root when trying to update" do
        patch :update, params: { id: user_post.id, post: { content: "Updated" } }
        expect(response).to redirect_to(root_path)
        expect(flash[:alert]).to eq('You must be logged in to access this page.')
      end
    end

    context "when logged in as post owner" do
      before { login_as(user) }

      it "updates own post successfully" do
        patch :update,
              params: { id: user_post.id, post: { content: "Updated content" } },
              format: :json
        
        expect(response).to be_successful
        json = JSON.parse(response.body)
        expect(json['success']).to be true
        expect(json['content']).to eq("Updated content")
        
        user_post.reload
        expect(user_post.content).to eq("Updated content")
      end

      it "can update the language of own post" do
        patch :update,
              params: { id: user_post.id, post: { language_id: spanish.id } },
              format: :json
        
        expect(response).to be_successful
        user_post.reload
        expect(user_post.language).to eq(spanish)
      end
    end

    context "when logged in as different user" do
      before { login_as(other_user) }

      it "returns forbidden when trying to update someone else's post" do
        patch :update,
              params: { id: user_post.id, post: { content: "Hacked!" } },
              format: :json
        
        expect(response).to have_http_status(:forbidden)
        json = JSON.parse(response.body)
        expect(json['success']).to be false
        expect(json['error']).to include('not authorized')
        
        user_post.reload
        expect(user_post.content).to eq("My test post") # unchanged
      end
    end
  end

  describe "Deleting Posts" do
    context "when not logged in" do
      it "redirects to root when trying to delete" do
        delete :destroy, params: { id: user_post.id }
        expect(response).to redirect_to(root_path)
        expect(flash[:alert]).to eq('You must be logged in to access this page.')
      end
    end

    context "when logged in as post owner" do
      before { login_as(user) }

      it "deletes own post successfully" do
        expect {
          delete :destroy, params: { id: user_post.id }, format: :json
        }.to change(Post, :count).by(-1)
        
        expect(response).to be_successful
        json = JSON.parse(response.body)
        expect(json['success']).to be true
        expect(json['message']).to include('deleted')
      end
    end

    context "when logged in as different user" do
      before { login_as(other_user) }

      it "returns forbidden when trying to delete someone else's post" do
        expect {
          delete :destroy, params: { id: user_post.id }, format: :json
        }.not_to change(Post, :count)
        
        expect(response).to have_http_status(:forbidden)
        json = JSON.parse(response.body)
        expect(json['success']).to be false
        expect(json['error']).to include('not authorized')
      end
    end
  end

  describe "Profile Page Access" do
    before { login_as(user) }

    it "creates posts that can be edited and deleted by the owner" do
      # create a post via JSON (as done from profile page)
      post :create,
           params: { post: { content: "Profile post", language_id: english.id } },
           format: :json
      
      json = JSON.parse(response.body)
      expect(json['success']).to be true
      expect(json).to have_key('post_html')
      
      # was the post created correctly?
      new_post = Post.last
      expect(new_post.content).to eq("Profile post")
      expect(new_post.user).to eq(user)
      
      # can the user edit it correctly? 
      patch :update,
            params: { id: new_post.id, post: { content: "Updated content" } },
            format: :json
      expect(response).to be_successful
      
      # can the user delete it?
      delete :destroy, params: { id: new_post.id }, format: :json
      expect(response).to be_successful
    end
  end
end
