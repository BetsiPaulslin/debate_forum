# app/models/category.rb
class Category < ApplicationRecord
  validates :name, presence: true
  validates :slug, presence: true, uniqueness: true

  has_many :debates

  # Optional: auto-generate slug from name
  before_validation :generate_slug, if: -> { name.present? && slug.blank? }

  private

  def generate_slug
    self.slug = name.parameterize
  end
end
