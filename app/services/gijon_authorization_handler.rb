# frozen_string_literal: true

class GijonAuthorizationHandler < Decidim::AuthorizationHandler
  attribute :document_number, String
  attribute :date_of_birth, Date

  validates :date_of_birth, presence: true
  validates :document_number, presence: true, numericality: { only_integer: true }

  validate :user_in_census
  validate :date_of_birth_matches

  def metadata
    {
      date_of_birth: date_of_birth&.strftime("%Y-%m-%d"),
      gender: response_gender,
      district_code: response_district,
      country: response_country
    }
  end

  def unique_id
    Digest::MD5.hexdigest("#{document_number}-#{Rails.application.secret_key_base}")
  end

  def response_birth
    Date.parse(response.xpath("//DATOSPERSONALES/HABFECNAC").text) if response.xpath("//DATOSPERSONALES/HABFECNAC").any?
  end

  def response_gender
    case response.xpath("//DATOSPERSONALES/HABELSEXO")&.text
    in ""
      "unknown"
    in "1"
      "male"
    in "2"
      "female"
    else
      "other"
    end
  end

  def response_district
    response.xpath("//DATOSPERSONALES/HABCODBARRIO")&.text
  end

  def response_country
    response.xpath("//DATOSPERSONALES/HABNACION")&.text
  end

  private

  def user_in_census
    return if response&.xpath("//DATOSPERSONALES")&.any?

    errors.add(:document_number, :not_in_census)
  end

  def date_of_birth_matches
    return if response&.xpath("//DATOSPERSONALES")&.empty?
    return if response_birth == date_of_birth

    errors.add(:date_of_birth, :invalid)
  end

  def response
    @response ||= GijonSoap.dni(document_number).data_response
  rescue StandardError => e
    Rails.logger.error "GIJON SOAP ERROR: #{e.message}"
    nil
  end
end
