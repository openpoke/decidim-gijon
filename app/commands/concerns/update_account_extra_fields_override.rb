# frozen_string_literal: true

module UpdateAccountExtraFieldsOverride
  extend ActiveSupport::Concern

  included do
    alias_method :gijon_original_update_personal_data, :update_personal_data

    private

    def update_personal_data
      gijon_original_update_personal_data
      @user.extended_data["name"] = @form.single_name
      @user.extended_data["surnames"] = @form.single_surnames
      @user.extended_data["dni"] = @form.dni
      @user.extended_data["gender"] = @form.gender
      @user.extended_data["birthdate"] = @form.birthdate
      @user.extended_data["hidden_profile"] = !@form.public_profile
    end
  end
end
