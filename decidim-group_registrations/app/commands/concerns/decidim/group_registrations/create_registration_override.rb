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
          notify_admins
        end

        def create_user_group
          @user_group = Decidim::UserGroup.create!(
            email: form.group_email,
            name: form.group_name,
            nickname: form.group_nickname,
            organization: form.current_organization,
            about: form.group_about,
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

        def notify_admins
          data = {
            event: "decidim.events.groups.user_group_created",
            event_class: Decidim::UserGroupCreatedEvent,
            resource: @user_group,
            affected_users: Decidim::User.org_admins_except_me(@user)
          }

          Decidim::EventsManager.publish(**data)
        end
      end
    end
  end
end
