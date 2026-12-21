class MapsController < ApplicationController

  def index
    @country = Country.find_by(alpha2: (params[:country]))
    @country_info = ISO3166::Country[params[:country]]
    @advisories = Advisory.where(country: @country).includes(:issuer)
                          .order(Advisory.arel_table[:pub_date].desc.nulls_last).to_a
    levels = @advisories.filter_map(&:level)
    @level = (levels.sum.to_f / levels.size).to_i if levels.any?
    @latest = @advisories.first
  end

  # Country shapes with each country's current average advisory level merged in.
  def countries
    # Caching policy (browsers revalidate, Cloudflare caches until the daily
    # purge) comes from ApplicationController#allow_edge_caching
    return unless stale?(etag: Advisory.maximum(:updated_at), public: true)

    levels = Country.joins(:advisories).group(:alpha2).average(:level)
    geojson = self.class.base_geojson.deep_dup
    geojson["features"].each do |feature|
      feature["properties"] ||= {}
      feature["properties"]["level"] = levels[feature["properties"]["iso_a2"]].to_i
    end

    render json: geojson, content_type: "application/geo+json"
  end

  def self.base_geojson
    @base_geojson ||= JSON.parse(File.read(Rails.root.join("static_data/countries.geojson")))
  end

end
