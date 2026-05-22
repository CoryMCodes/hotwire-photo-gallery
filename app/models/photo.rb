# frozen_string_literal: true

class Photo < ApplicationRecord
  has_many :likes, dependent: :destroy
  has_many :liked_by_users, through: :likes, source: :user

  scope :with_like_data, -> { includes(:likes).order(:photographer) }
  scope :search_by_photographer, lambda { |query|
    next all if query.blank?

    where('photographer LIKE ?', "%#{sanitize_sql_like(query)}%")
  }

  validates :photographer, :source_url, :image_url, presence: true
  validate :source_url_must_be_http_url

  def display_alt_text
    alt_text.presence || "Photo by #{photographer}"
  end

  def safe_source_url
    source_url
  end

  private

  def source_url_must_be_http_url
    return if source_url.blank?

    uri = URI.parse(source_url)
    errors.add(:source_url, 'must be an HTTP URL') unless uri.is_a?(URI::HTTP)
  rescue URI::InvalidURIError
    errors.add(:source_url, 'must be an HTTP URL')
  end
end
