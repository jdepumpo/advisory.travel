module CountriesHelper
  def advisory_level(advisory)
    case advisory
    when 1
      return advise = { name: "Normal Precautions", color: "bg-green-400" }
    when 2
      return advise = { name: "Increased Caution", color: "bg-yellow-400" }
    when 3
      return advise = { name: "Reconsider Travel", color: "bg-orange-400" }
    when 4
      return advise = { name: "Do Not Travel", color: "bg-red-400" }
    else
      return advise = { name: "—", color: "bg-gray-200" }
    end
  end

  LEVEL_STYLES = {
    1 => { name: "Normal Precautions", dot: "bg-green-600", badge: "bg-green-600 text-white", tint: "bg-green-50 text-green-800",
           desc: "Standard safety awareness. The lowest level both governments issue." },
    2 => { name: "Increased Caution", dot: "bg-yellow-500", badge: "bg-yellow-500 text-stone-900", tint: "bg-yellow-100 text-yellow-900",
           desc: "Heightened risks to safety and security. Stay alert and check local news." },
    3 => { name: "Reconsider Travel", dot: "bg-orange-600", badge: "bg-orange-600 text-white", tint: "bg-orange-100 text-orange-800",
           desc: "Serious risks. Think hard about whether your trip is essential." },
    4 => { name: "Do Not Travel", dot: "bg-red-700", badge: "bg-red-700 text-white", tint: "bg-red-100 text-red-800",
           desc: "Greatest risk to life. Both governments advise against any travel." }
  }.freeze
  NO_LEVEL_STYLE = { name: "No advisory", dot: "bg-stone-300", badge: "bg-stone-300 text-stone-900", tint: "bg-stone-100 text-stone-700", desc: "" }.freeze

  def advisory_level_style(level)
    LEVEL_STYLES.fetch(level.to_i, NO_LEVEL_STYLE)
  end

  def issuer_short_name(issuer_name)
    { "US" => "U.S.", "CA" => "Canada" }.fetch(issuer_name, issuer_name)
  end

  def advisory_level_fraction(advisory)
    return "<sup>#{advisory.level}</sup>&#x2044;<sub>4</sub>"
  end
end

def issuer_info(alpha2)
  case alpha2
  when "CA"
    issue_info = { gov: "Government of Canada", flag: "🇨🇦" }
  when "US"
    issue_info = { gov: "United States Department of State", flag: "🇺🇸" }
  else
    "—"
  end
end
