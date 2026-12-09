# frozen_string_literal: true

module Htmltoword
  module Helpers
    # Sets the document's language, which Word uses for spelling and grammar checking, in the template's parts
    module LanguageHelper
      DEFAULT_LANGUAGE = 'en-GB'

      LANGUAGE_PARTS = %w[word/styles.xml word/stylesWithEffects.xml word/settings.xml docProps/core.xml].freeze
      LANGUAGE_WORDML_NAMESPACE = 'http://schemas.openxmlformats.org/wordprocessingml/2006/main'
      DUBLIN_CORE_NAMESPACE = 'http://purl.org/dc/elements/1.1/'

      # A language tag such as 'en-GB', 'fr-FR' or 'de' (:en_gb also works); nil when the template's
      # language is kept
      def language_tag(value)
        return nil if value.nil? || value == false

        tag = value.to_s.strip.tr('_', '-')
        unless tag.match?(/\A[a-z]{2,3}(-[a-z0-9]{2,8})*\z/i)
          raise ArgumentError, "Unknown language #{value.inspect}; use a language tag such as 'en-GB'"
        end

        # Conventional case: language lower, region upper ('en-GB'), script title ('sr-Latn-RS')
        language, *subtags = tag.split('-')
        [language.downcase, *subtags.map { |subtag| subtag.length == 2 ? subtag.upcase : subtag.capitalize }].join('-')
      end

      def language_part?(name)
        @language && LANGUAGE_PARTS.include?(name)
      end

      def apply_language(name, xml)
        doc = Nokogiri::XML(xml)
        namespaces = { 'w' => LANGUAGE_WORDML_NAMESPACE }

        case name
        when 'word/settings.xml'
          # The language Word uses for theme fonts
          theme_font_lang = doc.at_xpath('//w:themeFontLang', namespaces)
          return xml unless theme_font_lang

          theme_font_lang['w:val'] = @language
        when 'docProps/core.xml'
          return xml unless doc.root

          dc_prefix = doc.root.namespace_definitions.find { |ns| ns.href == DUBLIN_CORE_NAMESPACE }&.prefix
          unless dc_prefix
            doc.root.add_namespace_definition('dc', DUBLIN_CORE_NAMESPACE)
            dc_prefix = 'dc'
          end
          language = doc.at_xpath('//dc:language', 'dc' => DUBLIN_CORE_NAMESPACE)
          unless language
            language = Nokogiri::XML::Node.new("#{dc_prefix}:language", doc)
            doc.root.add_child(language)
          end
          language.content = @language
        else
          set_style_languages(doc, namespaces)
        end

        doc.to_xml(save_with: Nokogiri::XML::Node::SaveOptions::AS_XML)
      end

      private

        # The default for all text, and any style that sets its own: only the language of Latin text
        # (w:val) changes, not those for East Asian (w:eastAsia) or right-to-left (w:bidi) text
        def set_style_languages(doc, namespaces)
          r_pr = doc.at_xpath('/w:styles/w:docDefaults/w:rPrDefault/w:rPr', namespaces)
          unless r_pr
            styles = doc.at_xpath('/w:styles', namespaces)
            return unless styles

            doc_defaults = doc.at_xpath('/w:styles/w:docDefaults', namespaces) ||
                           styles.prepend_child(Nokogiri::XML::Node.new('w:docDefaults', doc))
            r_pr_default = doc_defaults.at_xpath('w:rPrDefault', namespaces) ||
                           doc_defaults.prepend_child(Nokogiri::XML::Node.new('w:rPrDefault', doc))
            r_pr = r_pr_default.add_child(Nokogiri::XML::Node.new('w:rPr', doc))
          end
          unless r_pr.at_xpath('w:lang', namespaces)
            lang = Nokogiri::XML::Node.new('w:lang', doc)
            # CT_RPr puts only eastAsianLayout, specVanish and oMath after lang
            if (following = r_pr.at_xpath('w:eastAsianLayout | w:specVanish | w:oMath', namespaces))
              following.add_previous_sibling(lang)
            else
              r_pr.add_child(lang)
            end
          end

          doc.xpath('/w:styles/w:docDefaults//w:lang | /w:styles/w:style//w:lang[@w:val]', namespaces).each do |lang|
            lang['w:val'] = @language
          end
        end
    end
  end
end
