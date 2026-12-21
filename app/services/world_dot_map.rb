# A lightweight world map for the home page: a grid of dots over land, each
# coloured by its country's advisory level.
#
# Dot positions are computed once from static_data/countries.geojson by
# `rails countries:dot_map` and saved to static_data/world_dots.json, so a page
# view only has to sort dots into one SVG path per level (no JS, no map tiles).
class WorldDotMap
  SOURCE_PATH = Rails.root.join("static_data/countries.geojson")
  DOTS_PATH = Rails.root.join("static_data/world_dots.json")

  STEP = 1.5 # degrees between dots
  NORTH = 82.0 # crop the poles: nobody needs dots on Antarctica
  SOUTH = -56.0

  # Light tints of the level colours, readable on the brand green.
  LEVEL_COLORS = { 0 => "#57806B", 1 => "#4ADE80", 2 => "#FACC15", 3 => "#FB923C", 4 => "#F87171" }.freeze

  class << self
    # levels: { "FR" => 2, ... } (alpha-2 code => overall level, 1-4)
    def svg(levels, **attrs)
      data = dots
      by_level = Hash.new { |h, k| h[k] = [] }
      data["dots"].each do |iso, points|
        level = levels[iso].to_i
        level = 0 unless LEVEL_COLORS.key?(level)
        by_level[level].concat(points)
      end

      body = by_level.sort.map { |level, points| %(<path stroke="#{LEVEL_COLORS[level]}" d="#{path_data(points)}"/>) }.join
      extra = attrs.map { |k, v| %( #{k.to_s.dasherize}="#{ERB::Util.html_escape(v)}") }.join
      %(<svg xmlns="http://www.w3.org/2000/svg" viewBox="-1 -1 #{data["cols"] + 1} #{data["rows"] + 1}" ) +
        %(fill="none" stroke-width="0.62" stroke-linecap="square"#{extra}>#{body}</svg>)
    end

    def dots
      @dots ||= JSON.parse(File.read(DOTS_PATH))
    end

    # Rebuild static_data/world_dots.json from the country shapes.
    def generate!
      features = JSON.parse(File.read(SOURCE_PATH))["features"].flat_map do |feature|
        iso = feature.dig("properties", "iso_a2")
        polygons(feature["geometry"]).map { |rings| [iso, bbox(rings.first), rings] }
      end

      cols = (360 / STEP).round
      rows = ((NORTH - SOUTH) / STEP).round
      taken = {}
      result = Hash.new { |h, k| h[k] = [] }

      rows.times do |row|
        lat = NORTH - (row * STEP)
        cols.times do |col|
          lon = -180 + (STEP / 2) + (col * STEP)
          iso, = features.find { |_, box, rings| in_box?(box, lon, lat) && in_polygon?(rings, lon, lat) }
          next if iso.nil? || iso == "-99"
          next if lon < -168 && iso != "US" # Russia's far east wraps across the date line

          taken[[col, row]] = true
          result[iso] << [col, row]
        end
      end

      # Countries too small to catch a grid point still get one dot, at the
      # nearest free spot to the middle of their outline.
      features.group_by(&:first).each do |iso, parts|
        next if iso.nil? || iso == "-99" || result.key?(iso)

        _, (x0, x1, y0, y1), = parts.max_by { |_, (a0, a1, b0, b1), _| (a1 - a0) * (b1 - b0) }
        col = ((((x0 + x1) / 2) + 180 - (STEP / 2)) / STEP).round
        row = ((NORTH - ((y0 + y1) / 2)) / STEP).round
        next unless col.between?(0, cols - 1) && row.between?(0, rows - 1)

        spot = [[0, 0], [1, 0], [-1, 0], [0, 1], [0, -1]].map { |dx, dy| [col + dx, row + dy] }.find { |s| !taken[s] }
        next unless spot

        taken[spot] = true
        result[iso] << spot
      end

      File.write(DOTS_PATH, JSON.generate(
        "source" => "static_data/countries.geojson, #{STEP}° grid (rails countries:dot_map)",
        "cols" => cols, "rows" => rows, "dots" => result.sort.to_h
      ) + "\n")
      result.values.sum(&:size)
    end

    private

    # Each dot is a zero-length line with a square cap. Dots go in reading order
    # and each one moves relative to the last ("m1 0h0"), which repeats so much
    # that it compresses to a fraction of its size.
    def path_data(points)
      px = py = 0
      points.sort_by { |x, y| [y, x] }.map.with_index do |(x, y), i|
        step = i.zero? ? "M#{x} #{y}h0" : "m#{x - px} #{y - py}h0"
        px, py = x, y
        step
      end.join
    end

    def polygons(geometry)
      geometry["type"] == "Polygon" ? [geometry["coordinates"]] : geometry["coordinates"]
    end

    def bbox(ring)
      xs = ring.map(&:first)
      ys = ring.map(&:last)
      [xs.min, xs.max, ys.min, ys.max]
    end

    def in_box?((x0, x1, y0, y1), x, y)
      x.between?(x0, x1) && y.between?(y0, y1)
    end

    def in_polygon?(rings, x, y)
      in_ring?(rings.first, x, y) && rings.drop(1).none? { |hole| in_ring?(hole, x, y) }
    end

    # Ray casting point-in-polygon.
    def in_ring?(ring, x, y)
      inside = false
      j = ring.size - 1
      ring.each_with_index do |(xi, yi), i|
        xj, yj = ring[j]
        inside = !inside if (yi > y) != (yj > y) && x < ((xj - xi) * (y - yi) / (yj - yi)) + xi
        j = i
      end
      inside
    end
  end
end
