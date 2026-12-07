require 'spec_helper'
require 'base64'
require 'securerandom'

describe Htmltoword::Document do
  let(:ns) do
    { 'w' => 'http://schemas.openxmlformats.org/wordprocessingml/2006/main',
      'r' => 'http://schemas.openxmlformats.org/officeDocument/2006/relationships' }
  end
  let(:header_part) { 'word/header_htmltoword.xml' }
  let(:footer_part) { 'word/footer_htmltoword.xml' }

  # 2x1 PNG
  let(:png) do
    ['89504E470D0A1A0A0000000D4948445200000002000000010802000000' \
     '7B40E85D0000000F49444154789C63F8CFC0F09F01000502FE02B1CB6EAB0000000049454E44AE426082'].pack('H*')
  end
  let(:png_data_uri) { "data:image/png;base64,#{Base64.strict_encode64(png)}" }

  def read_docx(docx)
    files = {}
    Zip::File.open_buffer(docx) { |zip| zip.each { |entry| files[entry.name] = zip.read(entry.name) unless entry.directory? } }
    files
  end

  def strict_xml(xml)
    Nokogiri::XML(xml) { |config| config.strict }
  end

  def references(files, element)
    strict_xml(files['word/document.xml']).xpath("//w:sectPr/w:#{element}", ns)
  end

  def relationship_target(files, rels_path, id)
    Nokogiri::XML(files[rels_path]).at_xpath("//xmlns:Relationship[@Id='#{id}']")&.[]('Target')
  end

  def only(set)
    expect(set.size).to eq(1)
    set.first
  end

  def text_of(node)
    node.xpath('.//w:t', ns).map(&:text).join
  end

  def instructions(xml)
    strict_xml(xml).xpath('//w:instrText', ns).map { |node| node.text.strip }
  end

  it 'adds no header or footer without the options' do
    files = read_docx(described_class.create('<p>Hi</p>'))

    expect(files.keys.grep(/header|footer/)).to be_empty
    expect(references(files, 'headerReference')).to be_empty
    expect(references(files, 'footerReference')).to be_empty
  end

  it 'makes the default header and footer from HTML' do
    files = read_docx(described_class.create('<p>Body</p>', header: '<p>Head <b>bold</b></p>', footer: '<p>Foot</p>'))

    header = strict_xml(files[header_part])
    expect(header.root.name).to eq('hdr')
    expect(text_of(header)).to eq('Head bold')
    expect(header.at_xpath('//w:b', ns)).not_to be_nil
    expect(strict_xml(files[footer_part]).root.name).to eq('ftr')
    expect(text_of(strict_xml(files[footer_part]))).to eq('Foot')
    expect(files['word/document.xml']).not_to include('Head')

    header_reference = references(files, 'headerReference').then { |set| only(set) }
    footer_reference = references(files, 'footerReference').then { |set| only(set) }
    expect(header_reference['w:type']).to eq('default')
    expect(relationship_target(files, 'word/_rels/document.xml.rels', header_reference['r:id'])).to eq('header_htmltoword.xml')
    expect(relationship_target(files, 'word/_rels/document.xml.rels', footer_reference['r:id'])).to eq('footer_htmltoword.xml')

    sect_pr = strict_xml(files['word/document.xml']).at_xpath('//w:body/w:sectPr', ns)
    expect(sect_pr.element_children.first(2).map(&:name)).to eq(%w[headerReference footerReference])

    content_types = Nokogiri::XML(files['[Content_Types].xml'])
    expect(content_types.at_xpath("//xmlns:Override[@PartName='/#{header_part}']")['ContentType']).to end_with('header+xml')
    expect(content_types.at_xpath("//xmlns:Override[@PartName='/#{footer_part}']")['ContentType']).to end_with('footer+xml')
  end

  it 'ends a footer that ends with a table with a paragraph' do
    files = read_docx(described_class.create('<p>Hi</p>', footer: '<table><tr><td>cell</td></tr></table>'))

    expect(strict_xml(files[footer_part]).root.element_children.map(&:name)).to eq(%w[tbl p])
  end

  it 'gives header links their own relationships' do
    files = read_docx(described_class.create('<p><a href="https://body.example">b</a></p>',
                                             header: '<p><a href="https://head.example">h</a></p>'))

    id = strict_xml(files[header_part]).at_xpath('//w:hyperlink', ns)['r:id']
    expect(relationship_target(files, 'word/_rels/header_htmltoword.xml.rels', id)).to eq('https://head.example')
    expect(Nokogiri::XML(files['word/_rels/header_htmltoword.xml.rels']).xpath('//xmlns:Relationship').size).to eq(1)
  end

  it 'stores header images apart from body images, with unique drawing ids' do
    image = %(<p><img src="#{png_data_uri}" style="width:2px;height:1px"></p>)
    files = read_docx(described_class.create(image, nil, true, header: image))

    id = strict_xml(files[header_part]).at_xpath('//a:blip', 'a' => 'http://schemas.openxmlformats.org/drawingml/2006/main')['r:embed']
    expect(relationship_target(files, 'word/_rels/header_htmltoword.xml.rels', id)).to eq('media/header_image1.png')
    expect(files['word/media/header_image1.png']).to eq(png.b)
    expect(files['word/media/image1.png']).to eq(png.b)

    drawing_ids = files.values_at('word/document.xml', header_part).flat_map { |xml| xml.scan(/<wp:docPr\b[^>]*?\sid="(\d+)"/).flatten }
    expect(drawing_ids.size).to eq(2)
    expect(drawing_ids).to eq(drawing_ids.uniq)
  end

  it 'adds the watermark to the generated header' do
    files = read_docx(described_class.create('<p>Hi</p>', header: '<p>Head</p>', watermark: png_data_uri))

    expect(references(files, 'headerReference').size).to eq(1)
    expect(files).not_to have_key('word/header_watermark.xml')
    expect(files[header_part]).to include('Watermark', 'Head')
  end

  describe 'page numbers' do
    it 'puts an Accent Bar 1 page number at the bottom by default' do
      files = read_docx(described_class.create('<p>Hi</p>', page_numbers: true))

      expect(files).not_to have_key(header_part)
      footer = strict_xml(files[footer_part])
      expect(instructions(files[footer_part])).to eq(['PAGE   \* MERGEFORMAT'])
      paragraph = footer.at_xpath('//w:p', ns)
      expect(paragraph.at_xpath('w:pPr/w:jc', ns)['w:val']).to eq('left')
      expect(paragraph.at_xpath('w:pPr/w:pBdr/w:top', ns)).not_to be_nil
      expect(paragraph.xpath('.//w:t', ns).map(&:text)).to eq(['1', ' | ', 'Page'])
    end

    it 'puts the page number after the footer content' do
      files = read_docx(described_class.create('<p>Hi</p>', footer: '<p>Foot</p>', page_numbers: true))

      paragraphs = strict_xml(files[footer_part]).xpath('/w:ftr/w:p', ns)
      expect(text_of(paragraphs.first)).to eq('Foot')
      expect(paragraphs.last.at_xpath('.//w:instrText', ns)).not_to be_nil
    end

    it 'puts the page number at the start of the header for the top of the page' do
      files = read_docx(described_class.create('<p>Hi</p>', header: '<p>Head</p>',
                                                            page_numbers: { position: :top, format: 'Accent Bar 1' }))

      expect(files).not_to have_key(footer_part)
      paragraphs = strict_xml(files[header_part]).xpath('/w:hdr/w:p', ns)
      expect(paragraphs.first.at_xpath('.//w:instrText', ns)).not_to be_nil
      # The bar goes between the number and the body
      expect(paragraphs.first.at_xpath('w:pPr/w:pBdr/w:bottom', ns)).not_to be_nil
      expect(text_of(paragraphs.last)).to eq('Head')
    end

    it 'supports the Plain Number formats' do
      { 'Plain Number 1' => 'left', 'Plain Number 2' => 'center', 'Plain Number 3' => 'right' }.each do |format, align|
        files = read_docx(described_class.create('<p>Hi</p>', page_numbers: { format: format }))

        footer = strict_xml(files[footer_part])
        expect(footer.at_xpath('//w:jc', ns)['w:val']).to eq(align)
        expect(footer.at_xpath('//w:pBdr', ns)).to be_nil
        expect(footer.xpath('//w:t', ns).map(&:text)).to eq(['1'])
      end
    end

    it 'supports the Bold Numbers formats, Page X of Y' do
      { 'Bold Numbers 1' => 'left', 'Bold Numbers 2' => 'center', 'Bold Numbers 3' => 'right' }.each do |format, align|
        files = read_docx(described_class.create('<p>Hi</p>', page_numbers: { 'format' => format }))

        expect(instructions(files[footer_part])).to eq(['PAGE   \* MERGEFORMAT', 'NUMPAGES   \* MERGEFORMAT'])
        expect(strict_xml(files[footer_part]).at_xpath('//w:jc', ns)['w:val']).to eq(align)
        expect(text_of(strict_xml(files[footer_part]))).to eq('Page 1 of 1')
      end
    end

    it 'accepts formats and positions as symbols' do
      files = read_docx(described_class.create('<p>Hi</p>', page_numbers: { position: :top_of_page, format: :plain_number_3 }))

      expect(strict_xml(files[header_part]).at_xpath('//w:jc', ns)['w:val']).to eq('right')
    end

    it 'rejects unknown formats and positions' do
      expect { described_class.create('<p>Hi</p>', page_numbers: { format: 'Accent Bar 9' }) }
        .to raise_error(ArgumentError, /Unknown page number format/)
      expect { described_class.create('<p>Hi</p>', page_numbers: { position: :left }) }
        .to raise_error(ArgumentError, /Unknown page number position/)
    end
  end

  context 'with a template that has a header and a footer' do
    let(:template_name) { SecureRandom.urlsafe_base64 }
    let(:part_type) { 'http://schemas.openxmlformats.org/officeDocument/2006/relationships' }

    before do
      Zip::File.open(template_file(nil)) do |source|
        Zip::OutputStream.open(tmp_path(template_name)) do |out|
          source.each do |entry|
            content = source.read(entry.name)
            case entry.name
            when 'word/document.xml'
              # The header reference has no w:type, which also makes it the default one
              content = content.sub(/<w:sectPr([^>]*)>/, '<w:sectPr\1><w:headerReference r:id="rId98"/>' \
                                                          '<w:footerReference w:type="default" r:id="rId99"/>')
            when 'word/_rels/document.xml.rels'
              content = content.sub('</Relationships>', %(<Relationship Id="rId98" Type="#{part_type}/header" Target="header1.xml"/>) +
                                                        %(<Relationship Id="rId99" Type="#{part_type}/footer" Target="footer1.xml"/></Relationships>))
            end
            out.put_next_entry(entry.name)
            out.write(content)
          end
          { 'word/header1.xml' => 'hdr', 'word/footer1.xml' => 'ftr' }.each do |name, root|
            out.put_next_entry(name)
            out.write(%(<w:#{root} xmlns:w="#{ns['w']}"><w:p><w:r><w:t>Template #{root}</w:t></w:r></w:p></w:#{root}>))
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

    it 'replaces the default header and keeps the template footer' do
      files = read_docx(described_class.create('<p>Hi</p>', template_name, header: '<p>Head</p>'))

      header_reference = references(files, 'headerReference').then { |set| only(set) }
      expect(relationship_target(files, 'word/_rels/document.xml.rels', header_reference['r:id'])).to eq('header_htmltoword.xml')
      footer_reference = references(files, 'footerReference').then { |set| only(set) }
      expect(relationship_target(files, 'word/_rels/document.xml.rels', footer_reference['r:id'])).to eq('footer1.xml')
    end

    it 'replaces the default footer for page numbers' do
      files = read_docx(described_class.create('<p>Hi</p>', template_name, page_numbers: true))

      footer_reference = references(files, 'footerReference').then { |set| only(set) }
      expect(relationship_target(files, 'word/_rels/document.xml.rels', footer_reference['r:id'])).to eq('footer_htmltoword.xml')
      expect(references(files, 'headerReference').size).to eq(1)
    end
  end

  describe 'tables placed and sized against the page' do
    let(:bar) do
      '<table data-position="page-top"><tr data-height="0.22cm">' \
        '<td class="ms-fill-F7CA0D" data-width="35.5%"></td><td class="ms-fill-15B6AF"></td></tr></table>'
    end
    let(:logo) { '<p class="center">Logo</p>' }

    def table_in(xml)
      strict_xml(xml).at_xpath('//w:tbl', ns)
    end

    def grid(table)
      table.xpath('w:tblGrid/w:gridCol', ns).map { |col| col['w:w'].to_i }
    end

    def expect_page_bar(table, page_width:, columns:)
      properties = table.at_xpath('w:tblPr', ns)
      placement = properties.at_xpath('w:tblpPr', ns)
      expect(placement.attributes.transform_values(&:value))
        .to include('horzAnchor' => 'page', 'vertAnchor' => 'page', 'tblpX' => '0', 'tblpY' => '0')
      expect(properties.at_xpath('w:tblOverlap', ns)['w:val']).to eq('overlap')
      expect(properties.at_xpath('w:tblW', ns).attributes.transform_values(&:value)).to eq('w' => page_width.to_s, 'type' => 'dxa')
      expect(properties.at_xpath('w:tblLayout', ns)['w:type']).to eq('fixed')
      expect(properties.xpath('w:tblCellMar/*', ns).map { |margin| [margin.name, margin['w:w']] })
        .to eq([%w[top 0], %w[left 0], %w[bottom 0], %w[right 0]])
      # Children in the order CT_TblPr requires
      expect(properties.element_children.map(&:name))
        .to eq(%w[tblStyle tblpPr tblOverlap tblW tblBorders tblLayout tblCellMar tblLook])

      expect(grid(table)).to eq(columns)
      row = table.at_xpath('w:tr', ns)
      expect(row.at_xpath('w:trPr/w:trHeight', ns).attributes.transform_values(&:value)).to eq('val' => '125', 'hRule' => 'exact')
      cells = row.xpath('w:tc', ns)
      expect(cells.map { |cell| cell.at_xpath('w:tcPr/w:tcW', ns)['w:w'].to_i }).to eq(columns)
      expect(cells.map { |cell| cell.at_xpath('w:tcPr/w:shd', ns)['w:fill'] }).to eq(%w[F7CA0D 15B6AF])
      # The empty cells' paragraphs fit in the 0.22cm row
      cells.each do |cell|
        expect(cell.at_xpath('w:p/w:pPr/w:spacing', ns).attributes.transform_values(&:value))
          .to include('before' => '0', 'after' => '0')
        expect(cell.at_xpath('w:p/w:pPr/w:rPr/w:sz', ns)['w:val']).to eq('2')
      end
    end

    it 'puts a colour bar across the top of the page in the header, before its paragraphs' do
      files = read_docx(described_class.create('<p>Hi</p>', header: bar + logo))

      header = strict_xml(files[header_part])
      expect_page_bar(table_in(files[header_part]), page_width: 12_240, columns: [4345, 7895])
      # The logo paragraph follows the table; nothing is added between them or after
      expect(header.root.element_children.map(&:name)).to eq(%w[tbl p])
      expect(text_of(header.root.element_children.last)).to eq('Logo')
    end

    it 'adds a paragraph after the table when the header is only the bar' do
      files = read_docx(described_class.create('<p>Hi</p>', header: bar))

      expect(strict_xml(files[header_part]).root.element_children.map(&:name)).to eq(%w[tbl p])
    end

    it 'places the same table in the body' do
      files = read_docx(described_class.create(bar + '<p>Body</p>'))

      expect_page_bar(table_in(files['word/document.xml']), page_width: 12_240, columns: [4345, 7895])
    end

    it 'puts a page-bottom table at the bottom of the page' do
      files = read_docx(described_class.create('<p>Hi</p>', footer: bar.sub('page-top', 'page-bottom')))

      expect(table_in(files[footer_part]).at_xpath('w:tblPr/w:tblpPr', ns)['w:tblpYSpec']).to eq('bottom')
    end

    it 'sizes columns from data-width in % and absolute units, sharing the rest of the text width' do
      html = '<table><tr><td data-width="2cm">a</td><td>b</td><td data-width="25%">c</td></tr>' \
             '<tr><td colspan="2">d</td><td>e</td></tr></table>'
      table = table_in(read_docx(described_class.create(html))['word/document.xml'])

      # The default template's text is 12240 - 2 * 1440 twips wide
      expect(grid(table)).to eq([1134, 5886, 2340])
      expect(table.at_xpath('w:tblPr/w:tblW', ns)['w:w']).to eq('9360')
      expect(table.at_xpath('w:tblPr/w:tblpPr', ns)).to be_nil
      expect(table.xpath('.//w:tcW', ns).map { |width| width['w:w'].to_i }).to eq([1134, 5886, 2340, 7020, 2340])
      # tcW, then gridSpan, as CT_TcPr requires
      expect(table.xpath('w:tr[2]/w:tc[1]/w:tcPr/*', ns).map(&:name)).to eq(%w[tcW gridSpan])
    end

    it 'takes the text width from the margins option' do
      html = '<table><tr><td data-width="50%">a</td><td>b</td></tr></table>'
      docx = described_class.create(html, margins: { top: 2, right: 2, bottom: 2, left: 2 })

      # 12240 - 2 * 1134
      expect(grid(table_in(read_docx(docx)['word/document.xml']))).to eq([4986, 4986])
    end

    it 'keeps tables without widths as they were' do
      table = table_in(read_docx(described_class.create('<table><tr><td>a</td></tr></table>'))['word/document.xml'])

      expect(table.at_xpath('w:tblGrid', ns)).to be_nil
      expect(table.at_xpath('w:tblPr/w:tblW', ns)['w:type']).to eq('pct')
      expect(table.at_xpath('.//w:tcW', ns)).to be_nil
    end

    it 'keeps empty rows that show something, and leaves out the others' do
      html = '<table><tr><td></td></tr><tr><td class="ms-fill-FF0000"></td></tr>' \
             '<tr><td class="ms-border-top-single"></td></tr><tr data-height="1cm"><td></td></tr></table>'
      rows = table_in(read_docx(described_class.create(html))['word/document.xml']).xpath('w:tr', ns)

      expect(rows.size).to eq(3)
      expect(rows.last.at_xpath('w:trPr/w:trHeight', ns)['w:val']).to eq('567')
    end

    it 'keeps the normal paragraph in a cell with text in a row of exact height' do
      html = '<table><tr data-height="1cm"><td>text</td></tr></table>'
      cell = table_in(read_docx(described_class.create(html))['word/document.xml']).at_xpath('.//w:tc', ns)

      expect(cell.at_xpath('w:p/w:pPr/w:spacing', ns)).to be_nil
      expect(text_of(cell)).to eq('text')
    end

    context 'with an A4 template' do
      let(:template_name) { SecureRandom.urlsafe_base64 }

      before do
        Zip::File.open(template_file(nil)) do |source|
          Zip::OutputStream.open(tmp_path(template_name)) do |out|
            source.each do |entry|
              content = source.read(entry.name)
              content = content.sub('<w:pgSz w:w="12240" w:h="15840"/>', '<w:pgSz w:w="11906" w:h="16838"/>') if entry.name == 'word/document.xml'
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

      it 'makes the bar as wide as the page' do
        files = read_docx(described_class.create('<p>Hi</p>', template_name, header: bar + logo))

        # 35.5% of 11906 twips is 7.46 cm
        expect_page_bar(table_in(files[header_part]), page_width: 11_906, columns: [4227, 7679])
      end
    end
  end
end
