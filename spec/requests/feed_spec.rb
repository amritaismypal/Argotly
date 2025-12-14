require "rails_helper"

RSpec.describe "Feed", type: :request do
  before do
    allow_any_instance_of(NewsApi::AggregatorService)
      .to receive(:fetch_top_by_language)
      .and_return([])
  end

  it "renders the feed page with a language filter dropdown" do
    get feed_path

    expect(response).to have_http_status(:ok)

    body = response.body

    expect(body).to include('id="feed_form"')
    expect(body).to include("Filter by Languages")

    %w[EN ES FR].each do |code|
      expect(body).to include('name="languages[]"')
      expect(body).to include(%(value="#{code}"))
    end

    %w[English Spanish French].each do |label|
      expect(body).to include(label)
    end
  end

  it "filters posts by selected language" do
    user = User.create!(
      name: "Test User",
      email: "test@example.com"
    )

    english = Language.create!(name: "English", code: "EN")
    spanish = Language.create!(name: "Spanish", code: "ES")

    Post.create!(
      user: user,
      language: english,
      content: "Hello"
    )

    Post.create!(
      user: user,
      language: spanish,
      content: "Hola"
    )

    get feed_path, params: { languages: ["EN"] }

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Hello")
    expect(response.body).not_to include("Hola")
  end

  it "does not refresh news when articles are recent" do
    NewsArticle.create!(
      title: "Recent News",
      language: "EN",
      updated_at: Time.current
    )

    aggregator = instance_double(NewsApi::AggregatorService)
    allow(NewsApi::AggregatorService).to receive(:new).and_return(aggregator)
    expect(aggregator).not_to receive(:fetch_top_by_language)

    get feed_path
  end
end
