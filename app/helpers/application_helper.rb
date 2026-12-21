module ApplicationHelper
  include Heroicon::Engine.helpers

  def page_title
    "Travel Advisories | #{controller_name.humanize} | Travel advisories for countries around the world"
  end

  def body_class
    "#{controller_name}-#{action_name}"
  end

  def nav_link_class(section, extra = nil)
    base = "text-[15px] font-medium transition-colors #{extra}"
    if section == controller_name
      "#{base} text-stone-900"
    else
      "#{base} text-stone-600 hover:text-stone-900"
    end
  end

  def get_emoji_flag(alpha2)
    return ISO3166::Country[alpha2].emoji_flag
  end

  def time_ago(time_object)
    return "on an unknown date" if time_object.blank?

    "#{time_ago_in_words(time_object)} ago"
  end

  # For date-only values (like pub_date), where hours would be misleading.
  def days_ago(date)
    return "unknown date" if date.blank?

    days = (Date.current - date.to_date).to_i
    return "today" if days <= 0
    return "yesterday" if days == 1

    "#{days} days ago"
  end

  def format_time(time_object)
    l(time_object, format: :long)
  end
end
