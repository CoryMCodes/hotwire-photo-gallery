# frozen_string_literal: true

class PhotosController < ApplicationController
  def index
    @query = params[:query].to_s.strip
    @photos = Photo.with_like_data.search_by_photographer(@query)
  end

  def liked
    @photos = current_user.liked_photos.with_like_data
  end
end
