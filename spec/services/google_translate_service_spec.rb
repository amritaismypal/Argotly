require 'rails_helper'
require "google/cloud/translate/v3"

describe GoogleTranslateService do
  let(:service) { instance_double(Google::Cloud::Translate::V3::TranslationService::Client) }

  let(:translation) { double("Translation", translated_text: "gossip") }
  let(:response) { double("Response", translations: [translation]) }
  
  let(:api_error) { StandardError.new("API call failed") }

  before do
    allow(Rails.application.credentials).to receive(:dig).with(:google, :translation_key_json).and_return('{}')
    allow(Rails.application.credentials).to receive(:dig).with(:google, :translation_project_id).and_return('abc123')
    allow(Google::Cloud::Translate).to receive(:translation_service).and_return(service)
  end

  describe '.translate' do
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

    context 'when translation fails' do
      it 'logs and raises an error' do
        allow(service).to receive(:translate_text).and_raise(api_error)
        
        expect(Rails.logger).to receive(:error).with("Translation error: API call failed")
        
        expect {described_class.translate('chismosa', 'EN')}.to raise_error(RuntimeError, "Translation failed: API call failed")
      end
    end
  end
end
