class LanguagesController < ApplicationController
  def available
    languages = Language.all.order(:name)
    render json: { languages: languages.map { |l| { name: l.name, code: l.code } } }
  end
end
