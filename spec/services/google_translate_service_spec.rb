require 'rails_helper'
require "google/cloud/translate/v3"

describe GoogleTranslateService do
  let(:service) { instance_double(Google::Cloud::Translate::V3::TranslationService::Client) }

  let(:config_mock) { double("Config") }
  let(:mock_creds_json) { '{"type": "service_account", "project_id": "123"}' }
  let(:mock_project_id) { 'abc123' }

  let(:translation) { double("Translation", translated_text: "gossip") }
  let(:response) { double("Response", translations: [translation]) }
  
  let(:api_error) { StandardError.new("API call failed") }

  before do
    allow(Rails.application.credentials).to receive(:dig).with(:google, :translation_key_json).and_return(mock_creds_json)
    allow(Rails.application.credentials).to receive(:dig).with(:google, :translation_project_id).and_return(mock_project_id)
    allow(Google::Cloud::Translate).to receive(:translation_service).and_yield(config_mock).and_return(service)
    allow(config_mock).to receive(:credentials=)
  end

  describe '.translate' do
    context 'initialization' do
      it 'configures the credentials correctly' do
        expect(config_mock).to receive(:credentials=).with(JSON.parse(mock_creds_json))
        allow(service).to receive(:translate_text).and_return(response)
        described_class.translate('chismosa', 'EN')
      end
    end

    context 'when translation is successful' do
      it 'returns the translated text' do
        expect(service).to receive(:translate_text).with(
          contents: ['chismosa'],
          target_language_code: 'EN',
          parent: "projects/abc123/locations/global"
        ).and_return(response)

        result = described_class.translate('chismosa', 'EN')

        expect(result).to eq('gossip')
      end
    end

    context 'when translation response is empty' do
      it 'raises a translation empty error' do
        allow(service).to receive(:translate_text).and_return(double("Response", translations: []))
        expect {described_class.translate('chismosa', 'EN') }.to raise_error(RuntimeError, "Translation failed: Translation response was empty.")
      end
    end

    context 'when translation fails' do
      it 'logs and raises an error' do
        allow(service).to receive(:translate_text).and_raise(api_error)
        
        expect(Rails.logger).to receive(:error).with("Translation error: API call failed")
        
        expect {described_class.translate('chismosa', 'EN')}.to raise_error(RuntimeError, "Translation failed: API call failed")
      end
    end
  end
end
