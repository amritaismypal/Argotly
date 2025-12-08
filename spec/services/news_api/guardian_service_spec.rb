require 'rails_helper'
require 'webmock/rspec'

describe NewsApi::GuardianService do
  let(:api_key) { 'test-guardian-key' }
  let(:service) { described_class.new(api_key: api_key) }

  before do
    WebMock.disable_net_connect!(allow_localhost: true)
  end

  describe '#top_articles' do
    let(:base_url) { 'https://content.guardianapis.com/search' }

    context 'with successful API response' do
      it 'returns array of articles with correct structure' do
        response_body = {
          response: {
            results: [
              {
                webTitle: 'Breaking News: Tech Innovation',
                webUrl: 'https://example.com/article1',
                webPublicationDate: '2025-12-04T10:00:00Z',
                fields: {
                  headline: 'Breaking News: Tech Innovation',
                  trailText: 'Latest developments in technology sector',
                  bodyText: 'Full article text about technology innovations.'
                }
              },
              {
                webTitle: 'Global Markets Update',
                webUrl: 'https://example.com/article2',
                webPublicationDate: '2025-12-04T09:30:00Z',
                fields: {
                  headline: 'Global Markets Update',
                  trailText: 'Market indices show steady growth',
                  bodyText: 'Detailed market analysis and trends.'
                }
              }
            ]
          }
        }

        stub_request(:get, /#{Regexp.escape(base_url)}.*/).
          to_return(status: 200, body: response_body.to_json, headers: { 'Content-Type' => 'application/json' })

        articles = service.top_articles(page_size: 2)

        expect(articles).to be_an(Array)
        expect(articles.length).to eq(2)
        expect(articles.first).to include(
          title: 'Breaking News: Tech Innovation',
          url: 'https://example.com/article1',
          language: 'EN',
          source: 'guardian'
        )
        expect(articles.first[:published_at]).to be_a(Time)
      end

      it 'uses headline from fields if available' do
        response_body = {
          response: {
            results: [
              {
                webTitle: 'Web Title',
                webUrl: 'https://example.com/article',
                webPublicationDate: '2025-12-04T10:00:00Z',
                fields: {
                  headline: 'Field Headline',
                  trailText: 'Trail text'
                }
              }
            ]
          }
        }

        stub_request(:get, /#{Regexp.escape(base_url)}.*/).
          to_return(status: 200, body: response_body.to_json, headers: { 'Content-Type' => 'application/json' })

        articles = service.top_articles(page_size: 1)

        expect(articles.first[:title]).to eq('Field Headline')
      end

      it 'supports query parameter' do
        response_body = { response: { results: [] } }

        stub_request(:get, /#{Regexp.escape(base_url)}.*q=technology.*/).
          to_return(status: 200, body: response_body.to_json, headers: { 'Content-Type' => 'application/json' })

        articles = service.top_articles(q: 'technology', page_size: 10)

        expect(articles).to eq([])
        expect(WebMock).to have_requested(:get, /q=technology/)
      end

      it 'supports section parameter' do
        response_body = { response: { results: [] } }

        stub_request(:get, /#{Regexp.escape(base_url)}.*section=sport.*/).
          to_return(status: 200, body: response_body.to_json, headers: { 'Content-Type' => 'application/json' })

        articles = service.top_articles(section: 'sport', page_size: 10)

        expect(articles).to eq([])
        expect(WebMock).to have_requested(:get, /section=sport/)
      end
    end

    context 'when API response is empty' do
      it 'returns empty array' do
        stub_request(:get, /#{Regexp.escape(base_url)}.*/).
          to_return(status: 200, body: { response: { results: [] } }.to_json, headers: { 'Content-Type' => 'application/json' })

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

        expect(Rails.logger).to receive(:error).with(/Guardian API error/)

        articles = service.top_articles(page_size: 10)

        expect(articles).to eq([])
      end
    end

    context 'when API response is malformed JSON' do
      it 'returns empty array and logs error' do
        stub_request(:get, /#{Regexp.escape(base_url)}.*/).
          to_return(status: 200, body: 'invalid json', headers: { 'Content-Type' => 'application/json' })

        expect(Rails.logger).to receive(:error).with(/Guardian API error/)

        articles = service.top_articles(page_size: 10)

        expect(articles).to eq([])
      end
    end

    context 'article fields are optional' do
      it 'uses webTitle when headline is missing' do
        response_body = {
          response: {
            results: [
              {
                webTitle: 'Web Title Only',
                webUrl: 'https://example.com/article',
                webPublicationDate: '2025-12-04T10:00:00Z',
                fields: {}
              }
            ]
          }
        }

        stub_request(:get, /#{Regexp.escape(base_url)}.*/).
          to_return(status: 200, body: response_body.to_json, headers: { 'Content-Type' => 'application/json' })

        articles = service.top_articles(page_size: 1)

        expect(articles.first[:title]).to eq('Web Title Only')
      end

      it 'prioritizes trailText for description' do
        response_body = {
          response: {
            results: [
              {
                webTitle: 'Article',
                webUrl: 'https://example.com/article',
                webPublicationDate: '2025-12-04T10:00:00Z',
                fields: {
                  trailText: 'Trail text description',
                  bodyText: 'Long body text'
                }
              }
            ]
          }
        }

        stub_request(:get, /#{Regexp.escape(base_url)}.*/).
          to_return(status: 200, body: response_body.to_json, headers: { 'Content-Type' => 'application/json' })

        articles = service.top_articles(page_size: 1)

        expect(articles.first[:description]).to eq('Trail text description')
      end

      it 'falls back to bodyText when trailText is missing' do
        response_body = {
          response: {
            results: [
              {
                webTitle: 'Article',
                webUrl: 'https://example.com/article',
                webPublicationDate: '2025-12-04T10:00:00Z',
                fields: {
                  bodyText: 'First paragraph\nSecond paragraph'
                }
              }
            ]
          }
        }

        stub_request(:get, /#{Regexp.escape(base_url)}.*/).
          to_return(status: 200, body: response_body.to_json, headers: { 'Content-Type' => 'application/json' })

        articles = service.top_articles(page_size: 1)

        # The implementation splits by newline and takes the first part
        expect(articles.first[:description]).to include('First paragraph')
      end
    end
  end
end
