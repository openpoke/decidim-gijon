# frozen_string_literal: true

module Decidim
  module GroupRegistrations
    module CreateRegistrationOverride
      extend ActiveSupport::Concern

      included do
        alias_method :decidim_original_create_user, :create_user

        private

        def create_user
          decidim_original_create_user
          return @user if form.represent_a_group.blank?

          create_user_group
          create_membership
        end

        def create_user_group
          @user_group = Decidim::UserGroup.create!(
            email: form.group_email,
            name: form.group_name,
            nickname: form.group_nickname,
            organization: form.current_organization,
            about: form.group_about,
            avatar: form.group_avatar,
            extended_data: {
              phone: form.group_phone,
              document_number: form.group_document_number
            }
          )
        end

        def create_membership
          Decidim::UserGroupMembership.create!(
            user: @user,
            role: "creator",
            user_group: @user_group
          )
        end
      end
    end
  end
end
