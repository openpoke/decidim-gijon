# frozen_string_literal: true

module AccountFormExtraFieldsOverride
  extend ActiveSupport::Concern

  included do
    attribute :single_name, String
    attribute :single_surnames, String
    attribute :gender, String
    attribute :birthdate, Date
    attribute :dni, String
  end

  def map_model(user)
    super
    self.single_name = user.extended_data["name"]
    self.single_surnames = user.extended_data["surnames"]
    self.dni = user.extended_data["dni"]
    self.gender = user.extended_data["gender"]
    self.birthdate = user.extended_data["birthdate"]
  end
end
