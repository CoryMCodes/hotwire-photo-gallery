# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Photo likes', type: :system do
  it 'allows a user to like and unlike a photo' do
    user = User.create!(
      email: 'test@example.com',
      password: 'password123'
    )

    photo = Photo.create!(
      photographer: 'Test Photographerindex',
      source_url: 'https://example.com',
      image_url: 'https://example.com/photo.jpg'
    )

    visit new_user_session_path

    fill_in 'Email', with: user.email
    fill_in 'Password', with: 'password123'

    click_button 'Sign in'

    expect(page).to have_content('Test Photographer')
    expect(photo.likes.count).to eq(0)

    click_button 'Like photo by Test Photographerindex'

    expect(page).to have_css('.star-fill', visible: true)
    expect(page).to have_content('1 like')
    expect(photo.likes.reload.count).to eq(1)

    click_link 'Liked Photos'

    expect(page).to have_content('Test Photographerindex')

    click_button 'Unlike photo by Test Photographerindex'

    expect(page).to have_css('.star-line', visible: true)
    expect(page).to have_content('No liked photos yet')
    expect(photo.likes.reload.count).to eq(0)
  end
end
