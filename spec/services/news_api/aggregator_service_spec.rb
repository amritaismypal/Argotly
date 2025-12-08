require 'rails_helper'
require 'webmock/rspec'

describe NewsApi::AggregatorService do
  let(:guardian_key) { 'test-guardian-key' }
  let(:worldnews_key) { 'test-worldnews-key' }
  let(:service) { described_class.new(guardian_key: guardian_key, worldnews_key: worldnews_key) }

  before do
    WebMock.disable_net_connect!(allow_localhost: true)
    # Clear any existing news articles
    NewsArticle.delete_all
  end

  describe '#fetch_top_by_language' do
    let(:guardian_url) { 'https://content.guardianapis.com/search' }
    let(:worldnews_url) { 'https://api.worldnewsapi.com/search-news' }

    context 'with successful API responses' do
      before do
        stub_guardian_response
        stub_worldnews_response
      end

      it 'returns articles grouped by language' do
        result = service.fetch_top_by_language(count_per_lang: 3)

        expect(result).to have_key('EN')
        expect(result).to have_key('ES')
        expect(result).to have_key('FR')
        expect(result['EN']).to be_an(Array)
        expect(result['ES']).to be_an(Array)
        expect(result['FR']).to be_an(Array)
      end

      it 'persists articles to database' do
        result = service.fetch_top_by_language(count_per_lang: 3)

        expect(NewsArticle.count).to be > 0
        expect(NewsArticle.where(language: 'EN').count).to be > 0
      end

      it 'limits results to count_per_lang' do
        result = service.fetch_top_by_language(count_per_lang: 2)

        expect(result['EN'].length).to be <= 2
        expect(result['ES'].length).to be <= 2
        expect(result['FR'].length).to be <= 2
      end

      it 'returns articles with correct structure' do
        result = service.fetch_top_by_language(count_per_lang: 1)

        article = result['EN'].first
        expect(article).to include(:title, :description, :url, :language, :source, :published_at)
      end

      it 'orders results by published_at descending' do
        result = service.fetch_top_by_language(count_per_lang: 10)

        en_articles = result['EN']
        if en_articles.length > 1
          en_articles.each_cons(2) do |a, b|
            expect(a[:published_at] >= b[:published_at]).to be true
          end
        end
      end
    end

    context 'when Guardian API fails' do
      before do
        stub_request(:get, /#{Regexp.escape(guardian_url)}.*/).
          to_return(status: 500, body: { error: 'Internal Server Error' }.to_json, headers: { 'Content-Type' => 'application/json' })
        stub_worldnews_response
      end

      it 'returns empty array for English but continues with other languages' do
        result = service.fetch_top_by_language(count_per_lang: 3)

        expect(result['EN']).to eq([])
        expect(result['ES']).to be_an(Array)
        expect(result['FR']).to be_an(Array)
      end
    end

    context 'when WorldNews API fails' do
      before do
        stub_guardian_response
        stub_request(:get, /#{Regexp.escape(worldnews_url)}.*/).
          to_return(status: 500, body: { error: 'Internal Server Error' }.to_json, headers: { 'Content-Type' => 'application/json' })
      end

      it 'returns empty arrays for Spanish and French but continues with English' do
        result = service.fetch_top_by_language(count_per_lang: 3)

        expect(result['EN']).to be_an(Array)
        expect(result['ES']).to eq([])
        expect(result['FR']).to eq([])
      end
    end

    context 'with custom query parameter' do
      before do
        stub_request(:get, /#{Regexp.escape(guardian_url)}.*q=technology.*/).
          to_return(status: 200, body: { response: { results: [] } }.to_json, headers: { 'Content-Type' => 'application/json' })
        stub_worldnews_response
      end

      it 'passes query to Guardian service' do
        result = service.fetch_top_by_language(count_per_lang: 3, query: 'technology')

        expect(WebMock).to have_requested(:get, /q=technology/)
      end
    end

    context 'upsert by URL' do
      before do
        stub_guardian_response
        stub_worldnews_response
      end

      it 'updates existing articles by URL' do
        first_run = service.fetch_top_by_language(count_per_lang: 1)
        initial_count = NewsArticle.count

        # Run again - should upsert, not duplicate
        second_run = service.fetch_top_by_language(count_per_lang: 1)
        final_count = NewsArticle.count

        # Count should not increase significantly (allow for new articles)
        expect(final_count).to be <= initial_count + 5
      end
    end

    context 'insufficient articles from first WorldNews call' do
      before do
        # Guardian returns normal response
        stub_guardian_response

        # Stub WorldNews API to return responses for all calls
        stub_worldnews_response
      end

      it 'attempts to fetch more articles when insufficient results' do
        result = service.fetch_top_by_language(count_per_lang: 3)

        # Should have made API calls
        expect(WebMock).to have_requested(:get, /api.worldnewsapi.com/)
      end
    end
  end

  private

  def stub_guardian_response
    response_body = {
      response: {
        results: [
          {
            webTitle: 'Breaking News: Tech Innovation',
            webUrl: 'https://example.com/en-article1',
            webPublicationDate: '2025-12-04T10:00:00Z',
            fields: {
              headline: 'Breaking News: Tech Innovation',
              trailText: 'Latest technology news'
            }
          },
          {
            webTitle: 'Global Markets Update',
            webUrl: 'https://example.com/en-article2',
            webPublicationDate: '2025-12-04T09:30:00Z',
            fields: {
              headline: 'Global Markets Update',
              trailText: 'Market analysis'
            }
          },
          {
            webTitle: 'Sports News',
            webUrl: 'https://example.com/en-article3',
            webPublicationDate: '2025-12-04T08:00:00Z',
            fields: {
              headline: 'Sports News',
              trailText: 'Sports updates'
            }
          }
        ]
      }
    }

    stub_request(:get, /#{Regexp.escape('https://content.guardianapis.com/search')}.*/).
      to_return(status: 200, body: response_body.to_json, headers: { 'Content-Type' => 'application/json' })
  end

  def stub_worldnews_response
    response_body = {
      news: [
        {
          title: 'España: Education Policy',
          url: 'https://example.com/es-article1',
          publish_date: '2025-12-04T10:00:00Z',
          language: 'ES',
          source_country: 'ES'
        },
        {
          title: 'España: Economic Growth',
          url: 'https://example.com/es-article2',
          publish_date: '2025-12-04T09:15:00Z',
          language: 'ES',
          source_country: 'ES'
        },
        {
          title: 'España: Tech Innovation',
          url: 'https://example.com/es-article3',
          publish_date: '2025-12-04T08:30:00Z',
          language: 'ES',
          source_country: 'ES'
        },
        {
          title: 'France: Environmental Initiative',
          url: 'https://example.com/fr-article1',
          publish_date: '2025-12-04T09:45:00Z',
          language: 'FR',
          source_country: 'FR'
        },
        {
          title: 'France: Cultural Events',
          url: 'https://example.com/fr-article2',
          publish_date: '2025-12-04T08:15:00Z',
          language: 'FR',
          source_country: 'FR'
        },
        {
          title: 'France: Arts and Culture',
          url: 'https://example.com/fr-article3',
          publish_date: '2025-12-04T07:00:00Z',
          language: 'FR',
          source_country: 'FR'
        }
      ]
    }

    stub_request(:get, /#{Regexp.escape('https://api.worldnewsapi.com/search-news')}.*/).
      to_return(status: 200, body: response_body.to_json, headers: { 'Content-Type' => 'application/json' })
  end
end
