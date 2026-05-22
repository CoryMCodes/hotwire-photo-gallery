# frozen_string_literal: true

class AddPortfolioFieldsToPhotos < ActiveRecord::Migration[8.1]
  def change
    add_column :photos, :alt_text, :string
    add_column :photos, :likes_count, :integer, null: false, default: 0

    reversible do |dir|
      dir.up do
        execute <<~SQL.squish
          UPDATE photos
          SET likes_count = (
            SELECT COUNT(*)
            FROM likes
            WHERE likes.photo_id = photos.id
          )
        SQL
      end
    end
  end
end
