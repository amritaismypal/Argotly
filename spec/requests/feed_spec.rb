require "rails_helper"

RSpec.describe "Feed", type: :request do
  it "renders the feed page with language chips" do
    get feed_path  # or get "/feed"
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Spanish", "Hindi", "Portuguese", "French")
  end
end
