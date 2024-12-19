# frozen_string_literal: true

module Decidim
  module GroupRegistrations
    module RegistrationFormOverride
      extend ActiveSupport::Concern

      included do
        attribute :represent_a_group, AttributeObject::TypeMap::Boolean, default: false
        attribute :group_name, String
        attribute :group_email, String
        attribute :group_about, String
        attribute :group_document_number, String
        attribute :group_phone, String
        attribute :group_avatar, Decidim::Attributes::Blob

        validates :group_name, presence: true, if: ->(form) { form.represent_a_group.present? }
        validates :group_email, presence: true, "valid_email_2/email": { disposable: true }, if: ->(form) { form.represent_a_group.present? }
        validates :group_avatar, passthru: { to: Decidim::UserGroup }, if: ->(form) { form.represent_a_group.present? }

        def group_nickname
          generate_nickname(group_name, current_organization)
        end
      end
    end
  end
end
