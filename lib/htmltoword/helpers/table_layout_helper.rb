# frozen_string_literal: true

module Htmltoword
  module Helpers
    # Works out table sizes that tables.xslt can't: it doesn't know the page. Run on the HTML just before the
    # document XSLT, it adds the sizes in twips as data attributes:
    #   table: data-grid (the column widths) and data-table-width, when a cell sets data-width or the table
    #          is placed against the page (data-position="page-top" or "page-bottom")
    #   td/th: data-cell-width
    #   tr:    data-height-twips, from data-height (an exact row height)
    module TableLayoutHelper
      TWIPS_PER_UNIT = {
        'cm' => 1440 / 2.54,
        'mm' => 144 / 2.54,
        'in' => 1440,
        'pt' => 20,
        'px' => 15 # 96 px per inch
      }.freeze

      TABLE_PAGE_POSITIONS = %w[page-top page-bottom].freeze

      # '0.22cm', '12pt', '1in' or '20px' in twips, rounded; nil for anything else
      def length_in_twips(length)
        match = length.to_s.strip.match(/\A(\d+(?:\.\d+)?|\.\d+)\s*(cm|mm|in|pt|px)\z/i)
        return nil unless match

        (match[1].to_f * TWIPS_PER_UNIT[match[2].downcase]).round
      end

      # page: :width of the page and :content_width between the margins, in twips
      def layout_tables(source, page)
        # In document order, so a nested table's cell already has its width
        source.xpath('//table').each { |table| layout_table(table, page) }
        source
      end

      private

        def layout_table(table, page)
          rows = table.xpath('./tr | ./thead/tr | ./tbody/tr | ./tfoot/tr')
          rows.each do |row|
            height = length_in_twips(row['data-height'])
            row['data-height-twips'] = height.to_s if height&.positive?
          end

          cells = rows.map { |row| row.xpath('./td | ./th').to_a }
          on_page = TABLE_PAGE_POSITIONS.include?(table['data-position'])
          return unless on_page || cells.flatten.any? { |cell| cell['data-width'] }

          grid = column_widths(cells.find(&:any?) || [], available_width(table, page, on_page))
          return if grid.empty?

          table['data-grid'] = grid.join(' ')
          table['data-table-width'] = grid.sum.to_s
          cells.each do |row_cells|
            column = 0
            row_cells.each do |cell|
              span = column_span(cell)
              widths = grid[column, span]
              cell['data-cell-width'] = widths.sum.to_s if widths&.size == span
              column += span
            end
          end
        end

        def available_width(table, page, on_page)
          return page[:width] if on_page

          cell_width = table.ancestors('td, th').first&.[]('data-cell-width')
          cell_width ? cell_width.to_i : page[:content_width]
        end

        # The grid comes from the first row: a cell's width is shared by the columns it spans, and the
        # columns without one share what is left
        def column_widths(cells, available)
          columns = cells.flat_map do |cell|
            span = column_span(cell)
            width = cell_width(cell['data-width'], available)
            Array.new(span, width && width.to_f / span)
          end
          return [] if columns.empty?

          free = columns.count(nil)
          share = free.zero? ? 0 : [available - columns.compact.sum, 0].max.to_f / free
          round_keeping_sum(columns.map { |width| width || share })
        end

        def cell_width(value, available)
          value = value.to_s.strip
          return available * value.to_f / 100 if value.match?(/\A(\d+(?:\.\d+)?|\.\d+)\s*%\z/)

          length_in_twips(value)
        end

        def column_span(cell)
          [cell['colspan'].to_i, 1].max
        end

        # Rounds the column edges rather than the widths, so the columns add up to the rounded total
        def round_keeping_sum(widths)
          edges = widths.each_with_object([0.0]) { |width, sums| sums << sums.last + width }.map(&:round)
          edges.each_cons(2).map { |left, right| right - left }
        end
    end
  end
end
