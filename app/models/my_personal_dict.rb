class MyPersonalDict < ActiveRecord::Base
	belongs_to :user
	belongs_to :language

    # how to validate: https://guides.rubyonrails.org/active_record_validations.html
	before_validation :standardize

	validates :word, presence: { message: 'cannot be blank' }
	validates :definition, presence: { message: 'cannot be blank' }
	validates :language, presence: { message: 'must be specified' }

	validates :word, length: { maximum: 300, message: 'is too long' }
	validates :definition, length: { maximum: 300, message: 'is too long' }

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