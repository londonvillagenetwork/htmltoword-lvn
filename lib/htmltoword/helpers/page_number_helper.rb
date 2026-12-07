# frozen_string_literal: true

module Htmltoword
  module Helpers
    # Page numbers modelled on the designs of Word's Page Number gallery (Insert > Page Number)
    module PageNumberHelper
      PAGE_NUMBER_POSITIONS = %i[top bottom].freeze
      DEFAULT_PAGE_NUMBER_POSITION = :bottom
      DEFAULT_PAGE_NUMBER_FORMAT = 'Accent Bar 1'

      # Gallery name => alignment and design
      PAGE_NUMBER_FORMATS = {
        'Plain Number 1' => { align: 'left', design: :plain },
        'Plain Number 2' => { align: 'center', design: :plain },
        'Plain Number 3' => { align: 'right', design: :plain },
        'Accent Bar 1' => { align: 'left', design: :accent_bar },
        'Bold Numbers 1' => { align: 'left', design: :bold_numbers },
        'Bold Numbers 2' => { align: 'center', design: :bold_numbers },
        'Bold Numbers 3' => { align: 'right', design: :bold_numbers }
      }.freeze

      BOLD = '<w:b/><w:bCs/>'

      # true, or a hash with :position (:top or :bottom) and :format (a gallery name such as 'Plain Number 2',
      # or the same as a symbol: :plain_number_2). Returns nil when there are no page numbers.
      def page_number_options(value)
        return nil unless value

        options = value == true ? {} : value.to_h.transform_keys(&:to_sym)
        { position: page_number_position(options[:position]), format: page_number_format(options[:format]) }
      end

      # A paragraph holding the page number, for a header (top) or footer (bottom)
      def page_number_paragraph(format, position, style: nil)
        definition = PAGE_NUMBER_FORMATS.fetch(format)
        properties = +''
        properties << %(<w:pStyle w:val="#{style}"/>) if style
        if definition[:design] == :accent_bar
          # The bar sits between the number and the page text
          edge = position == :top ? 'bottom' : 'top'
          properties << %(<w:pBdr><w:#{edge} w:val="single" w:sz="4" w:space="1" w:color="D9D9D9" ) +
                        %(w:themeColor="background1" w:themeShade="D9"/></w:pBdr>)
        end
        properties << %(<w:jc w:val="#{definition[:align]}"/>)

        %(<w:p><w:pPr>#{properties}</w:pPr>#{page_number_runs(definition[:design])}</w:p>)
      end

      private

        def page_number_runs(design)
          case design
          when :plain
            field_runs('PAGE')
          when :accent_bar
            field_runs('PAGE', BOLD) +
              text_run(' | ', BOLD) +
              text_run('Page', '<w:color w:val="7F7F7F" w:themeColor="background1" w:themeShade="7F"/><w:spacing w:val="60"/>')
          when :bold_numbers
            text_run('Page ') + field_runs('PAGE', BOLD) + text_run(' of ') + field_runs('NUMPAGES', BOLD)
          end
        end

        # A complex field; Word updates the cached result when it lays out the header or footer
        def field_runs(instruction, properties = '')
          run_properties = properties.empty? ? '' : "<w:rPr>#{properties}</w:rPr>"
          %(<w:r>#{run_properties}<w:fldChar w:fldCharType="begin"/></w:r>) +
            %(<w:r>#{run_properties}<w:instrText xml:space="preserve"> #{instruction}   \\* MERGEFORMAT </w:instrText></w:r>) +
            %(<w:r>#{run_properties}<w:fldChar w:fldCharType="separate"/></w:r>) +
            %(<w:r><w:rPr>#{properties}<w:noProof/></w:rPr><w:t>1</w:t></w:r>) +
            %(<w:r>#{run_properties}<w:fldChar w:fldCharType="end"/></w:r>)
        end

        def text_run(text, properties = '')
          run_properties = properties.empty? ? '' : "<w:rPr>#{properties}</w:rPr>"
          %(<w:r>#{run_properties}<w:t xml:space="preserve">#{text}</w:t></w:r>)
        end

        def page_number_position(value)
          return DEFAULT_PAGE_NUMBER_POSITION if value.nil?

          # :top, 'bottom', 'Bottom of Page' and :top_of_page are all accepted
          position = value.to_s.downcase.sub(/[\s_-]*of[\s_-]*page\z/, '').to_sym
          return position if PAGE_NUMBER_POSITIONS.include?(position)

          raise ArgumentError, "Unknown page number position #{value.inspect}; use one of #{PAGE_NUMBER_POSITIONS.inspect}"
        end

        def page_number_format(value)
          return DEFAULT_PAGE_NUMBER_FORMAT if value.nil?

          key = normalize_format_name(value)
          format = PAGE_NUMBER_FORMATS.keys.find { |name| normalize_format_name(name) == key }
          return format if format

          raise ArgumentError, "Unknown page number format #{value.inspect}; use one of #{PAGE_NUMBER_FORMATS.keys.inspect}"
        end

        def normalize_format_name(name)
          name.to_s.downcase.gsub(/[^a-z0-9]/, '')
        end
    end
  end
end
