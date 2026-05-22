# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Photos', type: :request do
  describe 'GET /photos' do
    let(:user) do
      User.create!(
        email: 'viewer@example.com',
        password: 'password123'
      )
    end

    context 'when user is not logged in' do
      it 'redirects to the sign in page' do
        get photos_path

        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'when user is logged in' do
      it 'renders all photos' do
        10.times do |index|
          Photo.create!(
            photographer: "Photographer #{index}",
            source_url: "https://example.com/photos/#{index}",
            image_url: "https://example.com/photos/#{index}.jpg"
          )
        end

        sign_in user

        get photos_path

        expect(response).to have_http_status(:ok)
        expect(response.body.scan('pexels.com').length).to eq(10)
      end

      it 'filters photos by photographer' do
        Photo.create!(
          photographer: 'Ada Lovelace',
          source_url: 'https://example.com/ada',
          image_url: 'https://example.com/ada.jpg'
        )
        Photo.create!(
          photographer: 'Grace Hopper',
          source_url: 'https://example.com/grace',
          image_url: 'https://example.com/grace.jpg'
        )

        sign_in user

        get photos_path(query: 'Ada')

        expect(response.body).to include('Ada Lovelace')
        expect(response.body).not_to include('Grace Hopper')
      end
    end
  end

  describe 'GET /photos/liked' do
    it 'shows only the current user liked photos' do
      user = User.create!(
        email: 'liked@example.com',
        password: 'password123'
      )
      other_user = User.create!(
        email: 'other@example.com',
        password: 'password123'
      )
      liked_photo = Photo.create!(
        photographer: 'Liked Photographer',
        source_url: 'https://example.com/liked',
        image_url: 'https://example.com/liked.jpg'
      )
      other_photo = Photo.create!(
        photographer: 'Other Photographer',
        source_url: 'https://example.com/other',
        image_url: 'https://example.com/other.jpg'
      )

      Like.create!(user: user, photo: liked_photo)
      Like.create!(user: other_user, photo: other_photo)

      sign_in user

      get liked_photos_path

      expect(response.body).to include('Liked Photographer')
      expect(response.body).not_to include('Other Photographer')
    end
  end
end
