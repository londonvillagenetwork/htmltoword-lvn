require 'spec_helper'

describe 'Font sizes' do
  let(:ns) { { 'w' => 'http://schemas.openxmlformats.org/wordprocessingml/2006/main' } }

  def body_xml(html)
    source = Nokogiri::HTML(html.gsub(/>\s+</, '><'))
    result = Htmltoword::Document.new(template_file(nil)).transform_doc_xml(source)
    Nokogiri::XML("<w:body xmlns:w=\"#{ns['w']}\" xmlns:r=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships\">" \
                  "#{remove_declaration(result)}</w:body>") { |config| config.strict }
  end

  def runs(doc)
    doc.xpath('//w:r', ns)
  end

  def size_of(node, path = 'w:rPr')
    size = node.at_xpath("#{path}/w:sz", ns)&.[]('w:val')
    size_cs = node.at_xpath("#{path}/w:szCs", ns)&.[]('w:val')
    expect(size_cs).to eq(size)
    size
  end

  def run_text(run)
    run.at_xpath('w:br', ns) ? "\n" : run.xpath('w:t', ns).text
  end

  def sizes_by_text(doc)
    runs(doc).map { |run| [run_text(run), size_of(run)] }
  end

  describe Htmltoword::Helpers::FontSizeHelper do
    include Htmltoword::Helpers::FontSizeHelper

    it 'converts points and pixels (96 per inch) to half-points, rounded to the nearest' do
      expect(font_size_in_half_points('10pt')).to eq(20)
      expect(font_size_in_half_points('10.5pt')).to eq(21)
      expect(font_size_in_half_points('10.2 PT')).to eq(20)
      expect(font_size_in_half_points('16px')).to eq(24)
      expect(font_size_in_half_points('13px')).to eq(20) # 9.75pt
      expect(font_size_in_half_points('11px')).to eq(17) # 8.25pt
    end

    it 'takes a number without unit as points only where asked' do
      expect(font_size_in_half_points('10')).to be_nil
      expect(font_size_in_half_points('10', unitless: true)).to eq(20)
    end

    it 'ignores sizes it cannot read and keeps the rest within what Word allows' do
      ['', nil, '2em', '120%', 'small', '0pt', '-3pt', 'abc'].each do |size|
        expect(font_size_in_half_points(size, unitless: true)).to be_nil
      end
      expect(font_size_in_half_points('0.2pt')).to eq(2)
      expect(font_size_in_half_points('5000pt')).to eq(3276)
    end

    it 'reads font-size from the style, data-size taking precedence' do
      source = Nokogiri::HTML(<<~HTML)
        <p id="a" style="color: red; font-size: 10pt !important">a</p>
        <p id="b" style="FONT-SIZE:12px">b</p>
        <p id="c" data-size="9" style="font-size:20pt">c</p>
        <p id="d" style="font-size: 2em">d</p>
        <p id="e" data-font-size-half-points="40">e</p>
      HTML
      resolve_font_sizes(source)
      sizes = %w[a b c d e].map { |id| source.at_css("##{id}")['data-font-size-half-points'] }
      expect(sizes).to eq(['20', '18', '18', nil, nil])
    end
  end

  describe 'in the body' do
    it 'gives every run of a paragraph and its paragraph mark the size' do
      doc = body_xml('<p style="font-size:10pt">A <em>em</em> <b>b</b> <span>span</span> <u>u</u> end</p>')

      paragraph = doc.at_xpath('//w:p', ns)
      expect(size_of(paragraph, 'w:pPr/w:rPr')).to eq('20')
      expect(runs(doc).map { |run| size_of(run) }.uniq).to eq(['20'])
      # The spaces between the tags are removed with the whitespace between them
      expect(runs(doc).map { |run| run_text(run) }).to eq(['A ', 'em', 'b', 'span', 'u', ' end'])
    end

    it 'keeps one w:rPr with its children in the schema order' do
      doc = body_xml('<p data-size="10"><b><i><u>x</u></i></b> <sub>2</sub></p>')

      properties = runs(doc).map { |run| run.xpath('w:rPr', ns) }
      expect(properties.map(&:size).uniq).to eq([1])
      expect(properties.first.first.elements.map(&:name)).to eq(%w[b i sz szCs u])
      expect(properties.last.first.elements.map(&:name)).to eq(%w[sz szCs vertAlign])
    end

    it 'sizes the runs on either side of a br, and the break' do
      doc = body_xml('<p style="font-size:10pt">one<br>two <b>three<br>four</b></p>')

      expect(sizes_by_text(doc)).to eq([['one', '20'], ["\n", '20'], ['two ', '20'], ['three', '20'],
                                        ["\n", '20'], ['four', '20']])
    end

    it 'sizes links, putting w:sz between w:color and w:u' do
      doc = body_xml('<p style="font-size:10pt">see <a href="https://example.com">the site</a></p>')

      link_run = doc.at_xpath('//w:hyperlink/w:r', ns)
      expect(size_of(link_run)).to eq('20')
      expect(link_run.at_xpath('w:rPr', ns).elements.map(&:name)).to eq(%w[rStyle color sz szCs u])
      expect(size_of(runs(doc).first)).to eq('20')
    end

    it 'lets a nearer element override an outer size' do
      doc = body_xml('<div style="font-size:12pt"><p>outer <span style="font-size:8pt">inner</span></p>' \
                     '<p data-size="10">own</p></div>')

      expect(sizes_by_text(doc)).to eq([['outer ', '24'], ['inner', '16'], ['own', '20']])
      marks = doc.xpath('//w:p', ns).map { |paragraph| size_of(paragraph, 'w:pPr/w:rPr') }
      expect(marks).to eq(%w[24 20])
    end

    it 'sizes an empty paragraph mark' do
      doc = body_xml('<p style="font-size:10pt"></p><p>after</p>')

      paragraphs = doc.xpath('//w:p', ns)
      expect(size_of(paragraphs.first, 'w:pPr/w:rPr')).to eq('20')
      expect(paragraphs.last.at_xpath('w:pPr', ns)).to be_nil
    end

    it 'keeps the alignment before the paragraph mark' do
      doc = body_xml('<p class="center" style="font-size:9pt">x</p>')

      expect(doc.at_xpath('//w:pPr', ns).elements.map(&:name)).to eq(%w[jc rPr])
      expect(size_of(doc.at_xpath('//w:p', ns), 'w:pPr/w:rPr')).to eq('18')
    end

    it 'sizes headings, with the color in the paragraph mark' do
      doc = body_xml('<h2 class="color" data-color="FF0000" style="font-size:20pt">Title <span data-size="10">small</span></h2>')

      paragraph = doc.at_xpath('//w:p', ns)
      expect(paragraph.at_xpath('w:pPr', ns).elements.map(&:name)).to eq(%w[pStyle rPr])
      expect(paragraph.at_xpath('w:pPr/w:rPr', ns).elements.map(&:name)).to eq(%w[color sz szCs])
      expect(size_of(paragraph, 'w:pPr/w:rPr')).to eq('40')
      expect(sizes_by_text(doc)).to eq([['Title ', '40'], ['small', '20']])
      expect(runs(doc).map { |run| run.at_xpath('w:rPr/w:color', ns)['w:val'] }.uniq).to eq(['FF0000'])
    end

    it 'sizes list items, from the list or the item' do
      doc = body_xml('<ul style="font-size:10pt"><li>one <i>it</i></li><li style="font-size:8pt">two</li></ul>')

      marks = doc.xpath('//w:p', ns).map { |paragraph| size_of(paragraph, 'w:pPr/w:rPr') }
      expect(marks).to eq(%w[20 16])
      expect(doc.at_xpath('//w:pPr', ns).elements.map(&:name)).to eq(%w[pStyle numPr rPr])
      expect(sizes_by_text(doc)).to eq([['one ', '20'], ['it', '20'], ['two', '16']])
    end

    it 'sizes table cells and header cells' do
      doc = body_xml('<table><tr><th data-size="9">Head</th><td style="font-size:10pt">cell <b>bold</b></td></tr></table>')

      expect(sizes_by_text(doc)).to eq([['Head', '18'], ['cell ', '20'], ['bold', '20']])
      expect(runs(doc).first.at_xpath('w:rPr', ns).elements.map(&:name)).to eq(%w[b sz szCs])
      marks = doc.xpath('//w:p', ns).map { |paragraph| size_of(paragraph, 'w:pPr/w:rPr') }
      expect(marks).to eq(%w[18 20])
    end

    it 'sizes a whole section, its loose text and highlights included' do
      doc = body_xml('<div style="font-size:10pt"><h1>T</h1>loose<span class="h" data-style="yellow">hi</span></div>')

      expect(sizes_by_text(doc)).to eq([['T', '20'], ['loose', '20'], ['hi', '20']])
      expect(runs(doc).last.at_xpath('w:rPr', ns).elements.map(&:name)).to eq(%w[sz szCs highlight])
    end

    it 'leaves text without a size as it was' do
      doc = body_xml('<p>plain <b>bold</b></p><p style="font-size:2em">relative</p>')

      expect(doc.xpath('//w:sz | //w:szCs', ns)).to be_empty
    end
  end

  describe 'in the header and footer' do
    def read_docx(docx)
      files = {}
      Zip::File.open_buffer(docx) { |zip| zip.each { |entry| files[entry.name] = zip.read(entry.name) unless entry.directory? } }
      files
    end

    it 'sizes the runs and paragraph marks of the header and the footer' do
      files = read_docx(Htmltoword::Document.create('<p>Body</p>',
                                                    header: '<p style="font-size:10pt">Head <b>bold</b><br>two</p>',
                                                    footer: '<p data-size="8">Foot <a href="https://example.com">link</a></p>'))

      header = Nokogiri::XML(files['word/header_htmltoword.xml']) { |config| config.strict }
      footer = Nokogiri::XML(files['word/footer_htmltoword.xml']) { |config| config.strict }

      expect(sizes_by_text(header)).to eq([['Head ', '20'], ['bold', '20'], ["\n", '20'], ['two', '20']])
      expect(size_of(header.at_xpath('//w:p', ns), 'w:pPr/w:rPr')).to eq('20')
      expect(sizes_by_text(footer)).to eq([['Foot ', '16'], ['link', '16']])
      expect(size_of(footer.at_xpath('//w:p', ns), 'w:pPr/w:rPr')).to eq('16')

      body = Nokogiri::XML(files['word/document.xml'])
      expect(body.xpath('//w:body//w:r/w:rPr/w:sz', ns)).to be_empty
    end
  end
end
