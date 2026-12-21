class HomeController < ApplicationController
  POPULAR = %w[MX JP FR TH].freeze
  RECENT_LIMIT = 4

  def index
    countries = Country.order(name: :asc).to_a
    @averages = Advisory.group(:country_id).average(:level).transform_values(&:to_i)
    @source_counts = Advisory.group(:country_id).count

    @levels_by_country = countries.to_h { |country| [country.alpha2, @averages[country.id]] }
    @country_total = countries.size
    @level_counts = (1..4).index_with { |level| @averages.count { |_, avg| avg == level } }
    @unrated_count = @country_total - @level_counts.values.sum
    @last_refreshed = Advisory.maximum(:created_at)

    @search_index = countries.map do |country|
      level = @averages[country.id]
      { name: country.name, region: country.region.presence || "—", path: country_path(country.alpha2),
        level: level, label: advisory_level_style(level)[:name] }
    end

    @popular = countries.select { |c| POPULAR.include?(c.alpha2) }.sort_by { |c| POPULAR.index(c.alpha2) }
    @recent = Advisory.where.not(pub_date: nil).includes(:country, :issuer)
                      .order(pub_date: :desc, id: :desc).limit(40)
                      .uniq(&:country_id).first(RECENT_LIMIT)
    @regions = countries.map(&:region).compact_blank.uniq.sort
  end

  private

  def advisory_level_style(level) = helpers.advisory_level_style(level)
end
