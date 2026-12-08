require 'spec_helper'
require 'securerandom'

describe Htmltoword::Document do
  let(:ns) { { 'w' => 'http://schemas.openxmlformats.org/wordprocessingml/2006/main' } }
  let(:dc) { { 'dc' => 'http://purl.org/dc/elements/1.1/' } }

  def read_docx(docx)
    files = {}
    Zip::File.open_buffer(docx) { |zip| zip.each { |entry| files[entry.name] = zip.read(entry.name) unless entry.directory? } }
    files
  end

  def default_lang(files, part = 'word/styles.xml')
    Nokogiri::XML(files[part]).at_xpath('/w:styles/w:docDefaults/w:rPrDefault/w:rPr/w:lang', ns)
  end

  def theme_font_lang(files)
    Nokogiri::XML(files['word/settings.xml']).at_xpath('//w:themeFontLang', ns)['w:val']
  end

  def core_language(files)
    Nokogiri::XML(files['docProps/core.xml']).at_xpath('//dc:language', dc)&.text
  end

  it 'is English (UK) by default' do
    files = read_docx(described_class.create('<p>Colour</p>'))

    %w[word/styles.xml word/stylesWithEffects.xml].each do |part|
      expect(default_lang(files, part)['w:val']).to eq('en-GB')
    end
    expect(theme_font_lang(files)).to eq('en-GB')
    expect(core_language(files)).to eq('en-GB')
  end

  it 'changes only the language of Latin text' do
    lang = default_lang(read_docx(described_class.create('<p>Hi</p>', language: 'fr-FR')))

    expect(lang.attributes.transform_values(&:value)).to eq('val' => 'fr-FR', 'eastAsia' => 'ja-JP', 'bidi' => 'ar-SA')
  end

  it 'sets the language given' do
    files = read_docx(described_class.create('<p>Hallo</p>', language: 'de-DE'))

    expect(default_lang(files)['w:val']).to eq('de-DE')
    expect(theme_font_lang(files)).to eq('de-DE')
    expect(core_language(files)).to eq('de-DE')
  end

  it 'accepts symbols and any case' do
    expect(default_lang(read_docx(described_class.create('<p>Hi</p>', language: :en_us)))['w:val']).to eq('en-US')
    expect(default_lang(read_docx(described_class.create('<p>Hi</p>', language: 'EN-gb')))['w:val']).to eq('en-GB')
    expect(default_lang(read_docx(described_class.create('<p>Hi</p>', language: 'sr-latn-rs')))['w:val']).to eq('sr-Latn-RS')
  end

  it "keeps the template's language for nil" do
    files = read_docx(described_class.create('<p>Hi</p>', language: nil))

    expect(default_lang(files)['w:val']).to eq('en-US')
    expect(theme_font_lang(files)).to eq('en-US')
    expect(core_language(files)).to be_nil
  end

  it 'rejects what is not a language tag' do
    expect { described_class.create('<p>Hi</p>', language: 'English') }.to raise_error(ArgumentError, /Unknown language/)
  end

  context 'with a template whose styles set their own language and has no default one' do
    let(:template_name) { SecureRandom.urlsafe_base64 }

    before do
      Zip::File.open(template_file(nil)) do |source|
        Zip::OutputStream.open(tmp_path(template_name)) do |out|
          source.each do |entry|
            content = source.read(entry.name)
            if entry.name == 'word/styles.xml'
              content = content.sub(%r{<w:docDefaults>.*?</w:docDefaults>}m, '')
                               .sub(/(<w:style [^>]*w:styleId="Normal"[^>]*>.*?)(<\/w:style>)/m,
                                    '\1<w:rPr><w:lang w:val="de-DE" w:eastAsia="zh-CN"/></w:rPr>\2')
            end
            out.put_next_entry(entry.name)
            out.write(content)
          end
        end
      end
      @custom_templates_path = Htmltoword.config.custom_templates_path
      Htmltoword.config.custom_templates_path = File.dirname(tmp_path(template_name))
    end

    after do
      Htmltoword.config.custom_templates_path = @custom_templates_path
      File.delete(tmp_path(template_name)) if File.exist?(tmp_path(template_name))
    end

    it 'adds the default and changes the styles that set one' do
      files = read_docx(described_class.create('<p>Hi</p>', template_name))
      styles = Nokogiri::XML(files['word/styles.xml'])

      expect(default_lang(files)['w:val']).to eq('en-GB')
      expect(styles.root.element_children.first.name).to eq('docDefaults')
      normal = styles.at_xpath("//w:style[@w:styleId='Normal']//w:lang", ns)
      expect(normal.attributes.transform_values(&:value)).to eq('val' => 'en-GB', 'eastAsia' => 'zh-CN')
      # Styles that only set East Asian text's language are left alone
      expect(styles.xpath('//w:style//w:lang[not(@w:val)]', ns)).not_to be_empty
    end
  end
end
