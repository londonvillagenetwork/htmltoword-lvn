require 'spec_helper'

describe "XSLT to align div, p and td tags" do

  it "transforms br tags children of document body" do
    html = <<-EOL
  <!DOCTYPE html>
  <html>
  <head></head>
  <body>
    <p>Paragraph 1</p>
    <br>
    <p>Paragraph 2</p>
    <div>Paragraph 3</div>
    <br>
    <div>Paragraph 4</div>
  </body>
  </html>
    EOL
    expected_wordml = <<-EOL
  <w:p>
    <w:r>
      <w:t xml:space="preserve">Paragraph 1</w:t>
    </w:r>
  </w:p>
  <w:p>
    <w:r/>
  </w:p>
  <w:p>
    <w:r>
      <w:t xml:space="preserve">Paragraph 2</w:t>
    </w:r>
  </w:p>
  <w:p>
    <w:r>
      <w:t xml:space="preserve">Paragraph 3</w:t>
    </w:r>
  </w:p>
  <w:p>
    <w:r/>
  </w:p>
  <w:p>
    <w:r>
      <w:t xml:space="preserve">Paragraph 4</w:t>
    </w:r>
  </w:p>
    EOL
    compare_resulting_wordml_with_expected(html, expected_wordml.strip)
  end

  it "transforms br tags inside a br or p" do
    html = <<-EOL
  <!DOCTYPE html>
  <html>
  <head></head>
  <body>
    <div>
      <br>
      <div> Lorem ipsum 1 </div>
      <br>
      <p> Lorem ipsum 2 <br> Lorem ipsum 3 </p>
      <div> Lorem ipsum 4 <br> Lorem ipsum 5 </div>
    </div>
    <div> Lorem ipsum 6 <br> Lorem ipsum 7 </div>
    <p> Lorem ipsum 6 <br> Lorem ipsum 7 </p>
    <div>
      <br>
      <p>Lorem ipsum 8</p>
      <br>
      <p>Lorem ipsum 9 <br> Lorem ipsum 10</p>
    </div>
  </body>
  </html>
    EOL
    expected_wordml = <<-EOL
  <w:p>
    <w:r/>
  </w:p>
  <w:p>
    <w:r>
      <w:t xml:space="preserve"> Lorem ipsum 1 </w:t>
    </w:r>
  </w:p>
  <w:p>
    <w:r/>
  </w:p>
  <w:p>
    <w:r>
      <w:t xml:space="preserve"> Lorem ipsum 2 </w:t>
    </w:r>
    <w:r>
      <w:br/>
    </w:r>
    <w:r>
      <w:t xml:space="preserve"> Lorem ipsum 3 </w:t>
    </w:r>
  </w:p>
  <w:p>
    <w:r>
      <w:t xml:space="preserve"> Lorem ipsum 4 </w:t>
    </w:r>
  </w:p>
  <w:p>
    <w:r/>
  </w:p>
  <w:p>
    <w:r>
      <w:t xml:space="preserve"> Lorem ipsum 5 </w:t>
    </w:r>
  </w:p>
  <w:p>
    <w:r>
      <w:t xml:space="preserve"> Lorem ipsum 6 </w:t>
    </w:r>
  </w:p>
  <w:p>
    <w:r/>
  </w:p>
  <w:p>
    <w:r>
      <w:t xml:space="preserve"> Lorem ipsum 7 </w:t>
    </w:r>
  </w:p>
  <w:p>
    <w:r>
      <w:t xml:space="preserve"> Lorem ipsum 6 </w:t>
    </w:r>
    <w:r>
      <w:br/>
    </w:r>
    <w:r>
      <w:t xml:space="preserve"> Lorem ipsum 7 </w:t>
    </w:r>
  </w:p>
  <w:p>
    <w:r/>
  </w:p>
  <w:p>
    <w:r>
      <w:t xml:space="preserve">Lorem ipsum 8</w:t>
    </w:r>
  </w:p>
  <w:p>
    <w:r/>
  </w:p>
  <w:p>
    <w:r>
      <w:t xml:space="preserve">Lorem ipsum 9 </w:t>
    </w:r>
    <w:r>
      <w:br/>
    </w:r>
    <w:r>
      <w:t xml:space="preserve"> Lorem ipsum 10</w:t>
    </w:r>
  </w:p>
    EOL
    compare_resulting_wordml_with_expected(html, expected_wordml.strip)
  end

  it "transforms br tags inside lists" do
    html = <<-EOL
  <!DOCTYPE html>
  <html>
  <head></head>
  <body>
    <ol>
      <li>Text <br> new line</li>
      <li><div>Text inside div <br> new line</div></li>
      <li><p>Text inside p <br> new line</p></li>
      <li>Some text
        <br>
        <div>Text in div</div>
      </li>
    </ol>
  </body>
  </html>
    EOL
    expected_wordml = <<-EOL
  <w:p>
    <w:pPr>
      <w:pStyle w:val="ListParagraph"/>
      <w:numPr>
        <w:ilvl w:val="0"/>
        <w:numId w:val="1"/>
      </w:numPr>
    </w:pPr>
    <w:r>
      <w:t xml:space="preserve">Text </w:t>
    </w:r>
  </w:p>
  <w:p>
    <w:pPr>
      <w:pStyle w:val="ListParagraph"/>
      <w:numPr>
        <w:ilvl w:val="0"/>
        <w:numId w:val="0"/>
      </w:numPr>
    </w:pPr>
    <w:r/>
  </w:p>
  <w:p>
    <w:pPr>
      <w:pStyle w:val="ListParagraph"/>
      <w:numPr>
        <w:ilvl w:val="0"/>
        <w:numId w:val="0"/>
      </w:numPr>
      <w:ind w:left="720"/>
    </w:pPr>
    <w:r>
      <w:t xml:space="preserve"> new line</w:t>
    </w:r>
  </w:p>
  <w:p>
    <w:pPr>
      <w:pStyle w:val="ListParagraph"/>
      <w:numPr>
        <w:ilvl w:val="0"/>
        <w:numId w:val="1"/>
      </w:numPr>
    </w:pPr>
    <w:r>
      <w:t xml:space="preserve">Text inside div </w:t>
    </w:r>
    <w:r>
      <w:br/>
    </w:r>
    <w:r>
      <w:t xml:space="preserve"> new line</w:t>
    </w:r>
  </w:p>
  <w:p>
    <w:pPr>
      <w:pStyle w:val="ListParagraph"/>
      <w:numPr>
        <w:ilvl w:val="0"/>
        <w:numId w:val="1"/>
      </w:numPr>
    </w:pPr>
    <w:r>
      <w:t xml:space="preserve">Text inside p </w:t>
    </w:r>
    <w:r>
      <w:br/>
    </w:r>
    <w:r>
      <w:t xml:space="preserve"> new line</w:t>
    </w:r>
  </w:p>
  <w:p>
    <w:pPr>
      <w:pStyle w:val="ListParagraph"/>
      <w:numPr>
        <w:ilvl w:val="0"/>
        <w:numId w:val="1"/>
      </w:numPr>
    </w:pPr>
    <w:r>
      <w:t xml:space="preserve">Some text </w:t>
    </w:r>
  </w:p>
  <w:p>
    <w:pPr>
      <w:pStyle w:val="ListParagraph"/>
      <w:numPr>
        <w:ilvl w:val="0"/>
        <w:numId w:val="0"/>
      </w:numPr>
    </w:pPr>
    <w:r/>
  </w:p>
  <w:p>
    <w:pPr>
      <w:pStyle w:val="ListParagraph"/>
      <w:numPr>
        <w:ilvl w:val="0"/>
        <w:numId w:val="0"/>
      </w:numPr>
      <w:ind w:left="720"/>
    </w:pPr>
    <w:r>
      <w:t xml:space="preserve">Text in div</w:t>
    </w:r>
  </w:p>
    EOL
    compare_resulting_wordml_with_expected(html, expected_wordml.strip)
  end
  
  it "transforms br tags inside table cells" do
    html = <<-EOL
  <!DOCTYPE html>
  <html>
  <head></head>
  <body>
    <table>
      <tbody>
        <tr>
          <td><div>Inside a div <br> in a cell</div></td>
          <td>Inside a cell <br> no div</td>
          <td>
            <ul>
              <li>Text <br> new line</li>
              <li><div>Text inside div <br> new line</div></li>
              <li><p>Text inside p <br> new line</p></li>
            </ul>
          </td>
          <td>Some text
            <br>
            <p>Text inside p</p>
          </td>
        </tr>
      </tbody>
    </table>
  </body>
  </html>
    EOL
    expected_wordml = <<-EOL
  <w:tbl>
    <w:tblPr>
      <w:tblStyle w:val="TableGrid"/>
      <w:tblW w:w="5000" w:type="pct"/>
      <w:tblBorders>
        <w:top w:val="none" w:sz="0" w:space="0" w:color="auto"/>
        <w:left w:val="none" w:sz="0" w:space="0" w:color="auto"/>
        <w:bottom w:val="none" w:sz="0" w:space="0" w:color="auto"/>
        <w:right w:val="none" w:sz="0" w:space="0" w:color="auto"/>
        <w:insideH w:val="none" w:sz="0" w:space="0" w:color="auto"/>
        <w:insideV w:val="none" w:sz="0" w:space="0" w:color="auto"/>
      </w:tblBorders>
      <w:tblLook w:val="0600" w:firstRow="0" w:lastRow="0" w:firstColumn="0" w:lastColumn="0" w:noHBand="1" w:noVBand="1"/>
    </w:tblPr>
    <w:tr>
      <w:tc>
        <w:tcPr/>
        <w:p>
          <w:r>
            <w:t xml:space="preserve">Inside a div </w:t>
          </w:r>
          <w:r>
            <w:br/>
          </w:r>
          <w:r>
            <w:t xml:space="preserve"> in a cell</w:t>
          </w:r>
        </w:p>
      </w:tc>
      <w:tc>
        <w:tcPr/>
        <w:p>
          <w:r>
            <w:t xml:space="preserve">Inside a cell </w:t>
          </w:r>
        </w:p>
        <w:p>
          <w:r>
            <w:br/>
          </w:r>
        </w:p>
        <w:p>
          <w:r>
            <w:t xml:space="preserve"> no div</w:t>
          </w:r>
        </w:p>
      </w:tc>
      <w:tc>
        <w:tcPr/>
        <w:p>
          <w:pPr>
            <w:pStyle w:val="ListParagraph"/>
            <w:numPr>
              <w:ilvl w:val="0"/>
              <w:numId w:val="1"/>
            </w:numPr>
          </w:pPr>
          <w:r>
            <w:t xml:space="preserve">Text </w:t>
          </w:r>
        </w:p>
        <w:p>
          <w:pPr>
            <w:pStyle w:val="ListParagraph"/>
            <w:numPr>
              <w:ilvl w:val="0"/>
              <w:numId w:val="0"/>
            </w:numPr>
          </w:pPr>
          <w:r/>
        </w:p>
        <w:p>
          <w:pPr>
            <w:pStyle w:val="ListParagraph"/>
            <w:numPr>
              <w:ilvl w:val="0"/>
              <w:numId w:val="0"/>
            </w:numPr>
            <w:ind w:left="720"/>
          </w:pPr>
          <w:r>
            <w:t xml:space="preserve"> new line</w:t>
          </w:r>
        </w:p>
        <w:p>
          <w:pPr>
            <w:pStyle w:val="ListParagraph"/>
            <w:numPr>
              <w:ilvl w:val="0"/>
              <w:numId w:val="1"/>
            </w:numPr>
          </w:pPr>
          <w:r>
            <w:t xml:space="preserve">Text inside div </w:t>
          </w:r>
          <w:r>
            <w:br/>
          </w:r>
          <w:r>
            <w:t xml:space="preserve"> new line</w:t>
          </w:r>
        </w:p>
        <w:p>
          <w:pPr>
            <w:pStyle w:val="ListParagraph"/>
            <w:numPr>
              <w:ilvl w:val="0"/>
              <w:numId w:val="1"/>
            </w:numPr>
          </w:pPr>
          <w:r>
            <w:t xml:space="preserve">Text inside p </w:t>
          </w:r>
          <w:r>
            <w:br/>
          </w:r>
          <w:r>
            <w:t xml:space="preserve"> new line</w:t>
          </w:r>
        </w:p>
      </w:tc>
      <w:tc>
        <w:tcPr/>
        <w:p>
          <w:r>
            <w:t xml:space="preserve">Some text </w:t>
          </w:r>
        </w:p>
        <w:p>
          <w:r>
            <w:br/>
          </w:r>
        </w:p>
        <w:p>
          <w:r>
            <w:t xml:space="preserve">Text inside p</w:t>
          </w:r>
        </w:p>
      </w:tc>
    </w:tr>
  </w:tbl>
    EOL
    compare_resulting_wordml_with_expected(html, expected_wordml.strip)
  end

  describe "line breaks within text elements (Shift+Enter in Word)" do
    # Each paragraph as its runs: their text, or :br for a line break
    def paragraphs(html)
      source = Nokogiri::HTML(html.gsub(/>\s+</, '><'))
      wordml = Htmltoword::Document.new(template_file(nil)).transform_doc_xml(source)
      Nokogiri::XML("<root>#{wordml}</root>").remove_namespaces!.xpath('//p').map do |paragraph|
        paragraph.xpath('.//r').map { |run| run.at_xpath('br') ? :br : run.xpath('t').text }
      end
    end

    it "keeps the break in the paragraph for p" do
      expect(paragraphs('<p>One<br>Two<br><br>Three</p>')).to eq([['One', :br, 'Two', :br, :br, 'Three']])
    end

    it "keeps the break in the paragraph for headings, with their style" do
      %w[h1 h2 h3 h4 h5 h6].each do |heading|
        expect(paragraphs("<#{heading}>Title<br>Subtitle</#{heading}>")).to eq([['Title', :br, 'Subtitle']])
      end

      wordml = Htmltoword::Document.new(template_file(nil)).transform_doc_xml(Nokogiri::HTML('<h3>Title<br>Subtitle</h3>'))
      expect(Nokogiri::XML("<root>#{wordml}</root>").remove_namespaces!.xpath('//p').size).to eq(1)
      expect(wordml).to include('<w:pStyle w:val="Heading3"/>')
    end

    it "keeps the colour of a coloured heading on both lines" do
      wordml = Htmltoword::Document.new(template_file(nil))
                                   .transform_doc_xml(Nokogiri::HTML('<h2 class="color" data-color="FF0000">A<br>B</h2>'))
      runs = Nokogiri::XML("<root>#{wordml}</root>").remove_namespaces!.xpath('//r[t]')

      expect(runs.map { |run| run.at_xpath('rPr/color')&.[]('val') }).to eq(%w[FF0000 FF0000])
    end

    it "keeps the break inside inline elements" do
      expect(paragraphs('<p>a <span>x<br>y</span></p>')).to eq([['a ', 'x', :br, 'y']])
      expect(paragraphs('<p><b>x<br>y</b></p>')).to eq([['x', :br, 'y']])
      expect(paragraphs('<p><span class="h" data-style="green">x<br>y</span></p>')).to eq([['x', :br, 'y']])
      expect(paragraphs('<p><a href="https://example.com">x<br>y</a></p>')).to eq([['x', :br, 'y']])
      expect(paragraphs('<h3><span>x<br>y</span> z</h3>')).to eq([['x', :br, 'y', ' z']])
    end

    it "keeps a break that follows an inline element, and the text after it" do
      expect(paragraphs('<p>Head <b>bold</b><br>two</p>')).to eq([['Head ', 'bold', :br, 'two']])
      expect(paragraphs('<p>see <a href="https://example.com">link</a> then<br>next</p>'))
        .to eq([['see ', 'link', ' then', :br, 'next']])
      expect(paragraphs('<p><i>a</i><br><b>b</b><br>c</p>')).to eq([['a', :br, 'b', :br, 'c']])
      expect(paragraphs('<h2>Title <b>bold</b><br>two</h2>')).to eq([['Title ', 'bold', :br, 'two']])
      expect(paragraphs('<table><tr><th>Name <b>b</b><br>(full)</th></tr></table>')).to eq([['Name ', 'b', :br, '(full)']])
    end

    it "keeps an image that follows an inline element, and the text after it" do
      wordml = Htmltoword::Document.new(template_file(nil))
                                   .transform_doc_xml(Nokogiri::HTML('<p>x <b>b</b><img src="http://a/b.png" style="width:1px;height:1px">after</p>'))
      paragraph = Nokogiri::XML("<root>#{wordml}</root>").remove_namespaces!.at_xpath('//p')

      expect(paragraph.xpath('.//drawing').size).to eq(1)
      expect(paragraph.xpath('.//t').map(&:text)).to eq(['x ', 'b', 'after'])
    end

    it "keeps the break in a table header cell" do
      expect(paragraphs('<table><tr><th>Name<br>(full)</th></tr></table>')).to eq([['Name', :br, '(full)']])
    end

    it "keeps text without breaks in a single run" do
      expect(paragraphs('<h3>Plain <b>title</b></h3>')).to eq([['Plain title']])
    end
  end
end
