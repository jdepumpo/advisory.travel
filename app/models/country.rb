class Country < ApplicationRecord
  has_many :advisories

  # Overall advice for a country: the average of its active advisories, rounded
  # down, matching what the home and country pages show. A subquery rather than
  # a join, so filtering and sorting never list a country more than once.
  ransacker :overall_level, type: :integer do
    # No advisory counts as 0, so it sorts below level 1 and never matches a filter.
    Arel.sql("COALESCE((SELECT FLOOR(AVG(advisories.level)) FROM advisories WHERE advisories.country_id = countries.id), 0)")
  end

  def self.ransackable_attributes(_auth = nil) = %w[name region subregion overall_level]
  def self.ransackable_associations(_auth = nil) = %w[advisories]
end
