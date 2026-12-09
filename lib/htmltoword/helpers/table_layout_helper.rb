# frozen_string_literal: true

module Htmltoword
  module Helpers
    # Works out table sizes that tables.xslt can't: it doesn't know the page. Run on the HTML just before the
    # document XSLT, it adds the sizes in twips as data attributes:
    #   table: data-grid (the column widths) and data-table-width, when a cell sets data-width or the table
    #          is placed against the page (data-position="page-top" or "page-bottom")
    #   td/th: data-cell-width
    #   tr:    data-height-twips, from data-height (an exact row height)
    #   td/th: data-v-align (top, center or bottom), from vertical-align in the cell's style or its valign, else
    #          the row's
    # It also turns rowspans into Word's merged cells: in HTML a cell with rowspan has no cell in the rows below,
    # Word needs one at that place in each row. The first cell gets data-v-merge="restart" and a copy of it without
    # content, data-v-merge="continue", is put in each covered row.
    module TableLayoutHelper
      TWIPS_PER_UNIT = {
        'cm' => 1440 / 2.54,
        'mm' => 144 / 2.54,
        'in' => 1440,
        'pt' => 20,
        'px' => 15 # 96 px per inch
      }.freeze

      TABLE_PAGE_POSITIONS = %w[page-top page-bottom].freeze

      V_ALIGN_VALUES = { 'top' => 'top', 'middle' => 'center', 'center' => 'center', 'bottom' => 'bottom' }.freeze
      LAYOUT_ATTRIBUTES = %w[data-v-merge data-v-align].freeze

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
            row.xpath('./td | ./th').each do |cell|
              LAYOUT_ATTRIBUTES.each { |attribute| cell.remove_attribute(attribute) }
              v_align = vertical_alignment(cell) || vertical_alignment(row)
              cell['data-v-align'] = v_align if v_align
            end
          end
          # Before the widths, so that each row has a cell at every place in the grid
          table_sections(table).each { |section_rows| merge_row_spans(section_rows) }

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

        # top, center or bottom, from vertical-align in the style, else valign; nil for anything else
        def vertical_alignment(element)
          style_value = element['style'].to_s.split(';').reverse.map { |declaration| declaration.split(':', 2).map(&:strip) }
                                        .find { |property, _| property.to_s.casecmp?('vertical-align') }&.last
          [style_value, element['valign']].each do |value|
            v_align = V_ALIGN_VALUES[value.to_s.sub(/\s*!important\z/i, '').strip.downcase]
            return v_align if v_align
          end
          nil
        end

        # A rowspan reaches only within its section: the rows directly in the table, the thead, each tbody or
        # the tfoot
        def table_sections(table)
          sections = [table.xpath('./tr')] + table.xpath('./thead | ./tbody | ./tfoot').map { |section| section.xpath('./tr') }
          sections.map(&:to_a).reject(&:empty?)
        end

        # Places the cells in the grid as browsers do: each cell takes the first place in its row that no
        # rowspan from a row above covers. A rowspan running past the end of the section is ignored.
        def merge_row_spans(rows)
          covered = Hash.new { |hash, row_index| hash[row_index] = {} } # column => the cell starting the merge
          rows.each_with_index do |row, row_index|
            column = 0
            row.xpath('./td | ./th').each do |cell|
              column = continue_merges(covered[row_index], column) { |continuation| cell.add_previous_sibling(continuation) }
              span = row_span(cell)
              if span > 1 && row_index + span <= rows.size
                cell['data-v-merge'] = 'restart'
                (row_index + 1...row_index + span).each { |below| covered[below][column] ||= cell }
              end
              column += column_span(cell)
            end
            finish_row(row, covered[row_index], column)
          end
        end

        # Adds a continuation cell, with the block, for each merge covering the row from column on, until a
        # place is free; returns that place
        def continue_merges(covered, column)
          while (start = covered[column])
            yield continuation_cell(start)
            column += column_span(start)
          end
          column
        end

        # Merges covering the end of a row, after its last cell. Places left between them get an empty cell,
        # so that each continuation stays in its column.
        def finish_row(row, covered, column)
          last = covered.keys.max
          while last && column <= last
            column = continue_merges(covered, column) { |continuation| row.add_child(continuation) }
            next if column > last

            row.add_child(Nokogiri::XML::Node.new('td', row.document))
            column += 1
          end
        end

        # A copy of the cell starting a merge, without its content: Word draws the merged cell from all of
        # them, so it keeps the width, borders, fill and alignment
        def continuation_cell(start)
          continuation = Nokogiri::XML::Node.new(start.name, start.document)
          start.attributes.each_value do |attribute|
            continuation[attribute.name] = attribute.value unless %w[rowspan id].include?(attribute.name)
          end
          continuation['data-v-merge'] = 'continue'
          continuation
        end

        def row_span(cell)
          cell['rowspan'].to_s.strip.match?(/\A\d+\z/) ? cell['rowspan'].to_i : 1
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
