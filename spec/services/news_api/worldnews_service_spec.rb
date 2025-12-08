require 'rails_helper'
require 'webmock/rspec'

describe NewsApi::WorldnewsService do
  let(:api_key) { 'test-worldnews-key' }
  let(:service) { described_class.new(api_key: api_key) }

  before do
    WebMock.disable_net_connect!(allow_localhost: true)
  end

  describe '#top_articles' do
    let(:base_url) { 'https://api.worldnewsapi.com/search-news' }

    context 'with successful API response' do
      it 'returns array of articles with correct structure' do
        response_body = {
          news: [
            {
              title: 'España: Nuevas Políticas',
              url: 'https://example.com/es-article',
              publish_date: '2025-12-04T10:00:00Z',
              summary: 'Spanish news summary',
              text: 'Detailed Spanish news',
              language: 'ES',
              source_country: 'ES'
            },
            {
              title: 'France: Initiative Écologique',
              url: 'https://example.com/fr-article',
              publish_date: '2025-12-04T09:30:00Z',
              summary: 'French news summary',
              text: 'Detailed French news',
              language: 'FR',
              source_country: 'FR'
            }
          ]
        }

        stub_request(:get, /#{Regexp.escape(base_url)}.*/).
          to_return(status: 200, body: response_body.to_json, headers: { 'Content-Type' => 'application/json' })

        articles = service.top_articles(country: 'ES,FR', page_size: 10)

        expect(articles).to be_an(Array)
        expect(articles.length).to eq(2)
        expect(articles.first).to include(
          title: 'España: Nuevas Políticas',
          url: 'https://example.com/es-article',
          language: 'ES',
          source: 'worldnews'
        )
        expect(articles.first[:published_at]).to be_a(Time)
      end

      it 'supports country parameter' do
        response_body = { news: [] }

        stub_request(:get, /#{Regexp.escape(base_url)}.*source-countries=ES.*/).
          to_return(status: 200, body: response_body.to_json, headers: { 'Content-Type' => 'application/json' })

        articles = service.top_articles(country: 'ES', page_size: 10)

        expect(articles).to eq([])
        expect(WebMock).to have_requested(:get, /source-countries=ES/)
      end

      it 'handles comma-separated countries' do
        response_body = { news: [] }

        stub_request(:get, /#{Regexp.escape(base_url)}.*source-countries=ES.*FR.*/).
          to_return(status: 200, body: response_body.to_json, headers: { 'Content-Type' => 'application/json' })

        articles = service.top_articles(country: 'ES,FR', page_size: 10)

        expect(articles).to eq([])
      end

      it 'handles HTML entities in title' do
        response_body = {
          news: [
            {
              title: 'Article &amp; News "Title" with &lt;entities&gt;',
              url: 'https://example.com/article',
              publish_date: '2025-12-04T10:00:00Z',
              language: 'EN',
              source_country: 'ES'
            }
          ]
        }

        stub_request(:get, /#{Regexp.escape(base_url)}.*/).
          to_return(status: 200, body: response_body.to_json, headers: { 'Content-Type' => 'application/json' })

        articles = service.top_articles(page_size: 10)

        expect(articles.first[:title]).to include('Article & News')
      end

      it 'extracts description from summary' do
        response_body = {
          news: [
            {
              title: 'Article Title',
              url: 'https://example.com/article',
              publish_date: '2025-12-04T10:00:00Z',
              summary: 'Summary description',
              text: 'Full article text',
              language: 'EN',
              source_country: 'ES'
            }
          ]
        }

        stub_request(:get, /#{Regexp.escape(base_url)}.*/).
          to_return(status: 200, body: response_body.to_json, headers: { 'Content-Type' => 'application/json' })

        articles = service.top_articles(page_size: 10)

        expect(articles.first[:description]).to eq('Summary description')
      end

      it 'extracts description from text when summary is blank' do
        response_body = {
          news: [
            {
              title: 'Article Title',
              url: 'https://example.com/article',
              publish_date: '2025-12-04T10:00:00Z',
              summary: '',
              text: "First paragraph with content\nSecond paragraph",
              language: 'EN',
              source_country: 'ES'
            }
          ]
        }

        stub_request(:get, /#{Regexp.escape(base_url)}.*/).
          to_return(status: 200, body: response_body.to_json, headers: { 'Content-Type' => 'application/json' })

        articles = service.top_articles(page_size: 10)

        expect(articles.first[:description]).to eq('First paragraph with content')
      end

      it 'extracts source_country' do
        response_body = {
          news: [
            {
              title: 'Article',
              url: 'https://example.com/article',
              publish_date: '2025-12-04T10:00:00Z',
              language: 'ES',
              source_country: 'ES'
            }
          ]
        }

        stub_request(:get, /#{Regexp.escape(base_url)}.*/).
          to_return(status: 200, body: response_body.to_json, headers: { 'Content-Type' => 'application/json' })

        articles = service.top_articles(page_size: 10)

        expect(articles.first[:source_country]).to eq('ES')
      end

      it 'defaults to EN language when missing' do
        response_body = {
          news: [
            {
              title: 'Article',
              url: 'https://example.com/article',
              publish_date: '2025-12-04T10:00:00Z'
            }
          ]
        }

        stub_request(:get, /#{Regexp.escape(base_url)}.*/).
          to_return(status: 200, body: response_body.to_json, headers: { 'Content-Type' => 'application/json' })

        articles = service.top_articles(page_size: 10)

        expect(articles.first[:language]).to eq('EN')
      end
    end

    context 'when API returns empty results' do
      it 'returns empty array' do
        stub_request(:get, /#{Regexp.escape(base_url)}.*/).
          to_return(status: 200, body: { news: [] }.to_json, headers: { 'Content-Type' => 'application/json' })

        articles = service.top_articles(page_size: 10)

        expect(articles).to eq([])
      end
    end

    context 'when API returns error status' do
      it 'returns empty array on 404' do
        stub_request(:get, /#{Regexp.escape(base_url)}.*/).
          to_return(status: 404, body: { error: 'Not Found' }.to_json, headers: { 'Content-Type' => 'application/json' })

        articles = service.top_articles(page_size: 10)

        expect(articles).to eq([])
      end

      it 'returns empty array on 500' do
        stub_request(:get, /#{Regexp.escape(base_url)}.*/).
          to_return(status: 500, body: { error: 'Internal Server Error' }.to_json, headers: { 'Content-Type' => 'application/json' })

        articles = service.top_articles(page_size: 10)

        expect(articles).to eq([])
      end
    end

    context 'when API call times out' do
      it 'returns empty array and logs error' do
        stub_request(:get, /#{Regexp.escape(base_url)}.*/).
          to_raise(Timeout::Error.new('Request timed out'))

        expect(Rails.logger).to receive(:error).with(/WorldNews API error/)

        articles = service.top_articles(page_size: 10)

        expect(articles).to eq([])
      end
    end

    context 'when API response is malformed JSON' do
      it 'returns empty array and logs error' do
        stub_request(:get, /#{Regexp.escape(base_url)}.*/).
          to_return(status: 200, body: 'invalid json', headers: { 'Content-Type' => 'application/json' })

        expect(Rails.logger).to receive(:error).with(/WorldNews API error/)

        articles = service.top_articles(page_size: 10)

        expect(articles).to eq([])
      end
    end
  end
end
