# frozen_string_literal: true

module RegistrationFormExtraFieldsOverride
  extend ActiveSupport::Concern

  included do
    attribute :single_name, String
    attribute :single_surnames, String
    attribute :gender, String
    attribute :birthdate, Date
    attribute :dni, String
  end
end
