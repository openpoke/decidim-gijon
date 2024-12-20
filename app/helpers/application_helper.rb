# frozen_string_literal: true

module ApplicationHelper
  def gender_select_options
    {
      t("gijon.devise.registrations.extra_fields.man") => "M",
      t("gijon.devise.registrations.extra_fields.woman") => "F",
      t("gijon.devise.registrations.extra_fields.other") => "O"
    }
  end
end
