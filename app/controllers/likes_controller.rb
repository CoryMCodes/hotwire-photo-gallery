# frozen_string_literal: true

class LikesController < ApplicationController
  def create
    @photo = Photo.find(params[:photo_id])

    current_user.likes.create_or_find_by!(photo: @photo)
    @photo.reload

    render partial: 'photos/like_button', locals: { photo: @photo }
  end

  def destroy
    like = current_user.likes.find(params[:id])

    @photo = like.photo

    like.destroy!
    @photo.reload

    return render_liked_gallery if params[:context] == 'liked'

    render partial: 'photos/like_button', locals: { photo: @photo }
  end

  private

  def render_liked_gallery
    render turbo_stream: turbo_stream.replace(
      'liked-gallery',
      partial: 'photos/liked_gallery',
      locals: { photos: current_user.liked_photos.with_like_data }
    )
  end
end
