# frozen_string_literal: true

Rails.application.config.to_prepare do
  Decidim::RegistrationForm.include(RegistrationFormExtraFieldsOverride)
  Decidim::CreateRegistration.include(CreateRegistrationExtraFieldsOverride)
end
