class Clinic < ApplicationRecord
include PgSearch::Model

  belongs_to :user
  before_validation :remove_blank_choices
  validates :field, presence: true
  validates :clinic_name, presence: true
  # validates :address, presence: true
  validates :contact, presence: true
  has_one_attached :photo

  pg_search_scope :search_by_clinic,
  against: [ :clinic_name, :address, :species, :field ],
  using: {
    tsearch: { prefix: true }
  }

  private

  # Checkbox lists submit an extra blank value, so strip it before validating
  def remove_blank_choices
    self.species = Array(species).reject(&:blank?)
    self.field = Array(field).reject(&:blank?)
    self.languages = Array(languages).reject(&:blank?)
  end
end
