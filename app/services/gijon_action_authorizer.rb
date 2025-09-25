# frozen_string_literal: true

class GijonActionAuthorizer < Decidim::Verifications::DefaultActionAuthorizer
  def authorize
    return [:missing, { action: :authorize }] if authorization.blank?

    %w(over_16 over_18).each do |age_option|
      if options["age"] == age_option && !age_over?(age_option.split("_").last.to_i)
        return [:unauthorized, { fields: { date_of_birth: I18n.t("decidim.authorization_handlers.gijon_authorization_handler.errors.not_#{age_option}") } }]
      end
    end

    [:ok, {}]
  end

  def age
    options["age"]
  end

  def age_over?(years)
    return false if authorization.metadata["date_of_birth"].blank?

    dob = Date.parse(authorization.metadata["date_of_birth"])
    (Date.current - years.years) >= dob
  rescue StandardError => e
    Rails.logger.error "AGE CHECK ERROR: #{e.message}"
    true
  end
end
