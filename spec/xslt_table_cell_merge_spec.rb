require 'spec_helper'

describe 'XSLT for merged and vertically aligned table cells' do
  def table_rows(html)
    source = Nokogiri::HTML(html.gsub(/>\s+</, '><'))
    wordml = Htmltoword::Document.new(template_file(nil)).transform_doc_xml(source)
    Nokogiri::XML("<root>#{wordml.sub(/<\?xml .*?>/, "")}</root>").remove_namespaces!.xpath('//tbl/tr')
  end

  # Each cell as [text, merge], merge being :restart, :continue or nil
  def grid(rows)
    rows.map do |row|
      row.xpath('tc').map do |cell|
        merge = cell.at_xpath('tcPr/vMerge')
        [cell.xpath('.//t').map(&:text).join, merge && (merge['val'] == 'restart' ? :restart : :continue)]
      end
    end
  end

  def property(cell, path)
    cell.at_xpath("tcPr/#{path}")
  end

  describe 'rowspan' do
    it 'merges a cell in the first column down the rows it spans' do
      rows = table_rows(<<~HTML)
        <table>
          <tr>
            <td class="right" rowspan="2" style="vertical-align:middle">Black, Black British, Caribbean or African</td>
            <td class="center" rowspan="2" style="vertical-align:middle">36</td>
            <td class="left" style="vertical-align:middle">African</td>
            <td class="right" style="vertical-align:middle">23</td>
          </tr>
          <tr>
            <td class="left" style="vertical-align:middle">Caribbean</td>
            <td class="right" style="vertical-align:middle">14</td>
          </tr>
        </table>
      HTML

      expect(grid(rows)).to eq([
        [['Black, Black British, Caribbean or African', :restart], ['36', :restart], ['African', nil], ['23', nil]],
        [['', :continue], ['', :continue], ['Caribbean', nil], ['14', nil]]
      ])
      expect(rows.xpath('tc/tcPr/vAlign').map { |v_align| v_align['val'] }.uniq).to eq(['center'])
      # A continuation has one empty paragraph
      continuation = rows[1].at_xpath('tc')
      expect(continuation.xpath('p').size).to eq(1)
      expect(continuation.xpath('p/r')).to be_empty
    end

    it 'merges a cell in a middle column, repeating its borders and fill' do
      rows = table_rows('<table><tr><td>a1</td><td rowspan="3" class="ms-fill-FFCC00 ms-border-top-single">mid</td>' \
                        '<td>c1</td></tr><tr><td>a2</td><td>c2</td></tr><tr><td>a3</td><td>c3</td></tr></table>')

      expect(grid(rows)).to eq([
        [['a1', nil], ['mid', :restart], ['c1', nil]],
        [['a2', nil], ['', :continue], ['c2', nil]],
        [['a3', nil], ['', :continue], ['c3', nil]]
      ])
      rows.map { |row| row.xpath('tc')[1] }.each do |cell|
        expect(property(cell, 'shd')['fill']).to eq('FFCC00')
        expect(property(cell, 'tcBorders/top')['val']).to eq('single')
      end
    end

    it 'gives a continuation the width and gridSpan of a cell that also spans columns' do
      rows = table_rows('<table><tr><td colspan="2" rowspan="2" data-width="50%">wide</td><td>x</td></tr>' \
                        '<tr><td>y</td></tr><tr><td>p</td><td>q</td><td>r</td></tr></table>')

      expect(grid(rows)).to eq([
        [['wide', :restart], ['x', nil]],
        [['', :continue], ['y', nil]],
        [['p', nil], ['q', nil], ['r', nil]]
      ])
      start, continuation = rows[0].at_xpath('tc'), rows[1].at_xpath('tc')
      expect(property(continuation, 'gridSpan')['val']).to eq('2')
      expect(property(continuation, 'tcW')['w']).to eq(property(start, 'tcW')['w'])
      # The other columns line up with the grid
      expect(property(rows[1].xpath('tc')[1], 'tcW')['w']).to eq(property(rows[2].xpath('tc')[2], 'tcW')['w'])
    end

    it 'handles overlapping rowspans' do
      rows = table_rows('<table><tr><td rowspan="3">A</td><td>b1</td><td>c1</td></tr>' \
                        '<tr><td rowspan="2">B</td><td>c2</td></tr><tr><td>c3</td></tr></table>')

      expect(grid(rows)).to eq([
        [['A', :restart], ['b1', nil], ['c1', nil]],
        [['', :continue], ['B', :restart], ['c2', nil]],
        [['', :continue], ['', :continue], ['c3', nil]]
      ])
    end

    it 'keeps a row whose cells are all continuations' do
      rows = table_rows('<table><tr><td rowspan="2">A</td><td rowspan="2">B</td></tr><tr></tr></table>')

      expect(grid(rows)).to eq([[['A', :restart], ['B', :restart]], [['', :continue], ['', :continue]]])
    end

    it 'keeps a continuation in its column at the end of a short row' do
      rows = table_rows('<table><tr><td>1</td><td>2</td><td>3</td><td rowspan="2">4</td></tr><tr><td>x</td></tr></table>')

      expect(grid(rows)).to eq([
        [['1', nil], ['2', nil], ['3', nil], ['4', :restart]],
        [['x', nil], ['', nil], ['', nil], ['', :continue]]
      ])
    end

    it 'merges header cells' do
      rows = table_rows('<table><tr><th rowspan="2">Group</th><th>One</th></tr><tr><th>Two</th></tr></table>')

      expect(grid(rows)).to eq([[['Group', :restart], ['One', nil]], [['', :continue], ['Two', nil]]])
      expect(rows[1].at_xpath('tc[1]/p/r')).to be_nil
    end

    it 'ignores a rowspan running past the end of the table or its section' do
      expect(grid(table_rows('<table><tr><td rowspan="5">A</td><td>b</td></tr><tr><td>b2</td></tr></table>')))
        .to eq([[['A', nil], ['b', nil]], [['b2', nil]]])
      expect(grid(table_rows('<table><thead><tr><th rowspan="2">H</th><th>h</th></tr></thead>' \
                             '<tbody><tr><td>x</td><td>y</td></tr></tbody></table>')))
        .to eq([[['H', nil], ['h', nil]], [['x', nil], ['y', nil]]])
      expect(grid(table_rows('<table><tr><td rowspan="0">A</td><td rowspan="x">B</td></tr><tr><td>c</td></tr></table>')))
        .to eq([[['A', nil], ['B', nil]], [['c', nil]]])
    end
  end

  describe 'vertical alignment' do
    it 'reads vertical-align from the cell style, or valign, middle being center' do
      rows = table_rows('<table><tr><td style="vertical-align: middle">a</td><td style="VERTICAL-ALIGN:Bottom">b</td>' \
                        '<td valign="top">c</td><td valign="middle" style="vertical-align: baseline">d</td><td>e</td></tr></table>')

      expect(rows.xpath('tc').map { |cell| property(cell, 'vAlign')&.[]('val') }).to eq(['center', 'bottom', 'top', 'center', nil])
    end

    it 'applies the row\'s alignment to its cells, a cell\'s own taking precedence' do
      rows = table_rows('<table><tr style="vertical-align:middle"><td>a</td><td style="vertical-align:top">b</td>' \
                        '<th valign="bottom">c</th></tr><tr valign="bottom"><td>d</td></tr></table>')

      expect(rows.map { |row| row.xpath('tc').map { |cell| property(cell, 'vAlign')['val'] } })
        .to eq([%w[center top bottom], %w[bottom]])
    end
  end

  it 'puts the children of w:tcPr in the order the schema requires' do
    rows = table_rows('<table><tr><td rowspan="2" colspan="2" data-width="4cm" style="vertical-align:middle" ' \
                      'class="ms-border-top-single ms-fill-EEEEEE">a</td><td>b</td></tr><tr><td>c</td></tr>' \
                      '<tr><td>d</td><td>e</td><td>f</td></tr></table>')

    order = %w[tcW gridSpan vMerge tcBorders shd vAlign]
    rows[0..1].each do |row|
      expect(row.at_xpath('tc/tcPr').elements.map(&:name)).to eq(order)
    end
  end

  it 'makes a document Word can open' do
    docx = Htmltoword::Document.create('<table><tr><td rowspan="2" style="vertical-align:middle">A</td><td>b</td></tr>' \
                                       '<tr><td>c</td></tr></table>')
    xml = nil
    Zip::File.open_buffer(docx) { |zip| xml = zip.read('word/document.xml') }
    document = Nokogiri::XML(xml) { |config| config.strict }
    namespaces = { 'w' => 'http://schemas.openxmlformats.org/wordprocessingml/2006/main' }

    expect(document.xpath('//w:tc/w:tcPr/w:vMerge', namespaces).size).to eq(2)
    expect(document.xpath('//w:tc[w:tcPr/w:vMerge[not(@w:val)]]/w:p', namespaces).size).to eq(1)
  end
end
