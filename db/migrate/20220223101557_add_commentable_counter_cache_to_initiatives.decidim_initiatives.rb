# frozen_string_literal: true
# This migration comes from decidim_initiatives (originally 20200827154214)

class AddCommentableCounterCacheToInitiatives < ActiveRecord::Migration[5.2]
  class Initiative < ApplicationRecord
    self.table_name = :decidim_initiatives
    has_many :comments, class_name: "Decidim::Comments::Comment", as: :comment
  end
  def change
    add_column :decidim_initiatives, :comments_count, :integer, null: false, default: 0, index: true
    Initiative.reset_column_information
    Initiative.find_each(&:update_comments_count)
  end
end
