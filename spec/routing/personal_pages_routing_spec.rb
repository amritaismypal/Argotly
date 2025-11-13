require "rails_helper"

RSpec.describe "Personal pages routing", type: :routing do
  it "routes GET /users/:user_id/posts to posts#user" do
    expect(get: "/users/42/posts").to route_to("posts#user", user_id: "42")
  end

  it "routes GET /users/:user_id/dictionary to my_personal_dicts#user" do
    expect(get: "/users/42/dictionary").to route_to("my_personal_dicts#user", user_id: "42")
  end
end
