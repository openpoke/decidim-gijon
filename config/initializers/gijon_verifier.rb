# frozen_string_literal: true

Decidim::Verifications.register_workflow(:gijon_authorization_handler) do |workflow|
  workflow.form = "GijonAuthorizationHandler"
  workflow.action_authorizer = "GijonActionAuthorizer"
  workflow.options do |options|
    options.attribute :age, type: :select, choices: %w(any over_16 over_18), default: :any
  end
end
