class CountriesController < ApplicationController
  before_action :set_country, only: :show


  FILTER_KEYS = %w[name_i_cont region_eq subregion_eq overall_level_eq s].freeze
  # Older links (and search engines) still use these names.
  LEGACY_FILTER_KEYS = {
    "name_cont" => "name_i_cont",
    "region_start" => "region_eq",
    "subregion_start" => "subregion_eq",
    "advisories_level_eq" => "overall_level_eq"
  }.freeze

  def index
    @filters = filter_params
    @q = Country.ransack(@filters)
    @pagy, @countries = pagy(@q.result.includes(:advisories).order(name: :asc), limit: 30)
    @country_info = ISO3166::Country[@country]
    @regions = ISO3166::Data.cache.map {|_,v| v['region']}.uniq.sort.delete_if(&:blank?)
  end

  def show
    @country_info = ISO3166::Country[@country.alpha2]
    @advisories = Advisory.where(country: @country).includes(:issuer)
                          .order(Advisory.arel_table[:pub_date].desc.nulls_last).to_a
    levels = @advisories.filter_map(&:level)
    @level = (levels.sum.to_f / levels.size).to_i if levels.any?
    @latest = @advisories.first
  end

  private

  def filter_params
    raw = params[:q].respond_to?(:permit) ? params[:q].permit(*FILTER_KEYS, *LEGACY_FILTER_KEYS.keys).to_h : {}
    filters = raw.each_with_object({}) do |(key, value), out|
      out[LEGACY_FILTER_KEYS.fetch(key, key)] ||= value
    end
    # The region menu was set back to World: the subregion goes with it.
    filters.delete("subregion_eq") if filters.key?("region_eq") && filters["region_eq"].blank?
    filters = filters.compact_blank

    # A subregion belongs to one region: fill the region in so the region menu
    # shows it, and drop the subregion if someone picks a different region.
    if (subregion = filters["subregion_eq"])
      region = Country.where(subregion: subregion).pick(:region)
      if filters["region_eq"].present? && filters["region_eq"] != region
        filters.delete("subregion_eq")
      elsif region
        filters["region_eq"] = region
      end
    end

    filters
  end

  def set_country
    @country = Country.find_by!(alpha2: params[:id])
  end

end
