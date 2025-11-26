class MyPersonalDict < ActiveRecord::Base
	MAX_WORD_LENGTH = 50
	MAX_DEFINITION_LENGTH = 200
	belongs_to :user

    # how to validate: https://guides.rubyonrails.org/active_record_validations.html
	before_validation :standardize

	validates :word, presence: { message: 'cannot be blank' }
	validates :definition, presence: { message: 'cannot be blank' }

	validates :word, length: { maximum: MAX_WORD_LENGTH, message: 'is too long' }
	validates :definition, length: { maximum: MAX_DEFINITION_LENGTH, message: 'is too long' }

	validates :word, uniqueness: { scope: [:user_id, :language], case_sensitive: false, message: 'already exists in personal dictionary' }
	def standardize
		self.word = standardize_word(self.word)
		self.definition = standardize_def(self.definition)
	end

	def standardize_word(word)
        if word.nil?   
            return nil
        end
		w = word.to_s.strip
		w = w.downcase
        if w.blank?
            return nil
        end
        return w
	end

	def standardize_def(definition)
		if definition.nil?   
            return nil
        end
		d = definition.to_s.strip
        if d.blank?
            return nil
        end
        return d
	end
end