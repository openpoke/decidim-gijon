# frozen_string_literal: true

module ProfileCellOverride
  extend ActiveSupport::Concern

  included do
    alias_method :gijon_original_show, :show

    def show
      return render :hidden if instance_of?(Decidim::ProfileCell) && profile_holder.extended_data["hidden_profile"].present?

      gijon_original_show
    end
  end
end
