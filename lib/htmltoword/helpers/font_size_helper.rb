# frozen_string_literal: true

module Htmltoword
  module Helpers
    # Reads font sizes that the document XSLT can't parse: a css font-size in pt or px (96 per inch) in an
    # element's style, or data-size in points, which takes precedence. Run on the HTML just before the document
    # XSLT, it puts the size in half-points, Word's unit, in FONT_SIZE_ATTRIBUTE. The XSLT gives each run and
    # paragraph mark the size of the nearest element with one, so a size reaches everything inside the element.
    module FontSizeHelper
      FONT_SIZE_ATTRIBUTE = 'data-font-size-half-points'

      POINTS_PER_UNIT = {
        'pt' => 1,
        'px' => 0.75 # 96 px per inch, 72 pt per inch
      }.freeze

      # Word's font sizes run from 1 to 1638 points
      HALF_POINTS_RANGE = (2..3276).freeze

      # '10pt', '13px' or, with unitless, '10' in half-points, rounded to the nearest; nil for anything else
      def font_size_in_half_points(size, unitless: false)
        match = size.to_s.strip.match(/\A(\d+(?:\.\d+)?|\.\d+)\s*(pt|px)?\z/i)
        return nil unless match && (match[2] || unitless)

        points = match[1].to_f * POINTS_PER_UNIT[(match[2] || 'pt').downcase]
        (points * 2).round.clamp(HALF_POINTS_RANGE.min, HALF_POINTS_RANGE.max) if points.positive?
      end

      def resolve_font_sizes(source)
        # Only sizes read here count, not one written in the HTML
        source.xpath("//*[@#{FONT_SIZE_ATTRIBUTE}]").each { |element| element.remove_attribute(FONT_SIZE_ATTRIBUTE) }
        source.xpath('//*[@data-size or @style]').each do |element|
          half_points = font_size_in_half_points(element['data-size'], unitless: true) ||
                        font_size_in_half_points(style_font_size(element['style']))
          element[FONT_SIZE_ATTRIBUTE] = half_points.to_s if half_points
        end
        source
      end

      private

        # The last font-size declaration in a style attribute, as css takes it
        def style_font_size(style)
          declarations = style.to_s.split(';').map { |declaration| declaration.split(':', 2).map(&:strip) }
          size = declarations.reverse.find { |property, _| property.to_s.casecmp?('font-size') }&.last
          size&.sub(/\s*!important\z/i, '')
        end
    end
  end
end
