# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Like, type: :model do
  describe 'validations' do
    it 'does not allow a user to like the same photo more than once' do
      user = User.create!(
        email: 'test@example.com',
        password: 'password123'
      )

      photo = Photo.create!(
        photographer: 'Test Photographer',
        source_url: 'https://example.com',
        image_url: 'https://example.com/photo.jpg'
      )

      Like.create!(user: user, photo: photo)

      duplicate_like = Like.new(user: user, photo: photo)

      expect(duplicate_like).not_to be_valid
      expect(duplicate_like.errors[:user_id]).to include('has already been taken')
    end

    it 'keeps the photo like count in sync' do
      user = User.create!(
        email: 'counter@example.com',
        password: 'password123'
      )

      photo = Photo.create!(
        photographer: 'Test Photographer',
        source_url: 'https://example.com/counter',
        image_url: 'https://example.com/photo.jpg'
      )

      like = Like.create!(user: user, photo: photo)

      expect(photo.reload.likes_count).to eq(1)

      like.destroy!

      expect(photo.reload.likes_count).to eq(0)
    end
  end
end
