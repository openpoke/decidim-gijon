# frozen_string_literal: true

module AccountFormExtraFieldsOverride
  extend ActiveSupport::Concern

  included do
    attribute :single_name, String
    attribute :single_surnames, String
    attribute :gender, String
    attribute :birthdate, Date
    attribute :dni, String
    attribute :public_profile, Decidim::AttributeObject::TypeMap::Boolean, default: true
  end

  def map_model(user)
    super
    self.single_name = user.extended_data["name"]
    self.single_surnames = user.extended_data["surnames"]
    self.dni = user.extended_data["dni"]
    self.gender = user.extended_data["gender"]
    self.birthdate = user.extended_data["birthdate"]
    self.public_profile = user.extended_data["hidden_profile"].blank?
  end
end
