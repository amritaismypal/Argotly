require 'rails_helper'

RSpec.describe MyPersonalDict, type: :model do
  let(:user) { User.create!(name: "Dave", email: "dave@example.com") }
  let(:spanish) { Language.create!(name: "Spanish", code: "ES") }
  let(:english) { Language.create!(name: "English", code: "EN") }

  describe "validations" do
    it "is valid with given attributes" do
      dict = MyPersonalDict.new(user: user, word: "chismosa", definition: "A woman who gossips", language_id: spanish.id)
      expect(dict).to be_valid
    end

    it "is invalid without a word" do
      dict = MyPersonalDict.new(user: user, word: nil, definition: "a woman who gossips", language_id: spanish.id)
      expect(dict).not_to be_valid
      expect(dict.errors[:word]).to include("cannot be blank")
    end

    it "is invalid without a definition" do
      dict = MyPersonalDict.new(user: user, word: "Chismosa", definition: nil, language_id: spanish.id)
      expect(dict).not_to be_valid
      expect(dict.errors[:definition]).to include("cannot be blank")
    end

    it "is invalid with duplicate word for same user and language" do
      MyPersonalDict.create!(user: user, word: "Chismosa", definition: "A woman who gossips", language_id: spanish.id)
      duplicate = MyPersonalDict.new(user: user, word: "chismosa", definition: "Another meaning", language_id: spanish.id)
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:word]).to include("already exists in personal dictionary")
    end

    it "validates word and definition length" do
      dict = MyPersonalDict.new(user: user, word: "a" * 301, definition: "b" * 301, language_id: english.id)
      expect(dict).not_to be_valid
      expect(dict.errors[:word]).to include("is too long")
      expect(dict.errors[:definition]).to include("is too long")
    end
  end

  describe "standardization" do
    it "downcases and strips word" do
      dict = MyPersonalDict.create!(user: user, word: " Hello ", definition: "  Greeting  ", language_id: english.id)
      expect(dict.word).to eq("hello")
      expect(dict.definition).to eq("Greeting")
      expect(dict.language.name).to eq("English")
    end

    it "returns nil if word or definition is blank after strip" do
      dict = MyPersonalDict.new(user: user, word: "   ", definition: "   ", language_id: english.id)
      expect(dict.valid?).to be false
      expect(dict.errors[:word]).to include("cannot be blank")
      expect(dict.errors[:definition]).to include("cannot be blank")
    end
  end
end
