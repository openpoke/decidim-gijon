# frozen_string_literal: true

module CreateRegistrationExtraFieldsOverride
  extend ActiveSupport::Concern

  included do
    alias_method :gijon_original_create_user, :create_user

    private

    def create_user
      gijon_original_create_user
      @user.update!(
        extended_data: {
          name: form.single_name,
          surnames: form.single_surnames,
          dni: form.dni,
          gender: form.gender,
          birthdate: form.birthdate&.strftime("%Y-%m-%d")
        }
      )
    end
  end
end
