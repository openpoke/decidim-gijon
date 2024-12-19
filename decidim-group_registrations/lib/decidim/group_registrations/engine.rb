# frozen_string_literal: true

require "deface"

module Decidim
  module GroupRegistrations
    # This is an engine that performs user authorization.
    class Engine < ::Rails::Engine
      isolate_namespace Decidim::GroupRegistrations

      paths["db/migrate"] = nil
      paths["lib/tasks"] = nil

      config.to_prepare do
        Decidim::RegistrationForm.include(Decidim::GroupRegistrations::RegistrationFormOverride)
        Decidim::CreateRegistration.include(Decidim::GroupRegistrations::CreateRegistrationOverride)
      end
    end
  end
end
