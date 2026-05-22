# frozen_string_literal: true

# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

User.find_or_create_by!(email: 'demo@example.com') do |user|
  user.password = 'password123'
  user.password_confirmation = 'password123'
end

require 'csv'

csv_path = Rails.root.join('db/photos.csv')

CSV.foreach(csv_path, headers: true) do |row|
  photo = Photo.find_or_initialize_by(source_url: row['url'])
  photo.assign_attributes(
    photographer: row['photographer'],
    image_url: row['src.medium'],
    alt_text: row['alt']
  )
  photo.save!
end
