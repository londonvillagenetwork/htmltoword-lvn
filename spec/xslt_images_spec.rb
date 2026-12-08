require 'spec_helper'

describe "XSLT to include images" do
  it "generates correct image wordml from html" do
    html = <<-EOL
  <!DOCTYPE html>
  <html>
  <head></head>
  <body>
    <p><img src="https://placehold.it/250x100.png" alt="Fancy image description" style="width: 250px; height: 100px"></p>
    <p><img src="https://placehold.it/250x100.png" data-filename="image.jpg" style="height:100px; width:250px; margin-left:10px"></p>
    <p><img src="https://placehold.it/150x100.png" data-width="150px" style="width:250px; height:100px"></p>
    <p><img src="https://placehold.it/250x150.png" data-height="150px" style="width:250px; height:100px"></p>
    <p><img src="https://placehold.it/150x150.png" data-width="150px" data-height="150px" style="width:250px; height:100px"></p>
    <p><img src="https://placehold.it/150x150.png" data-width="150px" data-height="150px"></p>
    <p><img src="https://placehold.it/150x150.png"></p>
    <p><img src="https://placehold.it/150x150.png" style="border-radius: 8px;"></p>
    <div class="mediaobject">
      <img alt="" src="/placehold.it/150x150.png">
    </div>
    </body>
  </html>
    EOL

    expected_wordml = <<-EOL
    <w:p>
    <w:r>
    <w:drawing>
      <wp:inline distT="0" distB="0" distL="0" distR="0">
        <wp:extent cx="2381250" cy="952500"/>
        <wp:effectExtent l="0" t="0" r="0" b="0"/>
        <wp:docPr id="1" name="Picture 1"/>
        <wp:cNvGraphicFramePr>
          <a:graphicFrameLocks noChangeAspect="1"/>
        </wp:cNvGraphicFramePr>
        <a:graphic>
          <a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture">
            <pic:pic>
              <pic:nvPicPr>
                <pic:cNvPr id="1" title="Fancy image description" name="250x100.png"/>
                <pic:cNvPicPr/>
              </pic:nvPicPr>
              <pic:blipFill>
                <a:blip r:embed="rId8">
                  <a:extLst>
                    <a:ext uri="{28A0092B-C50C-407E-A947-70E740481C1C}">
                      <a14:useLocalDpi val="0"/>
                    </a:ext>
                  </a:extLst>
                </a:blip>
                <a:stretch>
                  <a:fillRect/>
                </a:stretch>
              </pic:blipFill>
              <pic:spPr>
                <a:xfrm>
                  <a:off x="0" y="0"/>
                  <a:ext cx="2381250" cy="952500"/>
                </a:xfrm>
                <a:prstGeom prst="rect">
                  <a:avLst/>
                </a:prstGeom>
              </pic:spPr>
            </pic:pic>
          </a:graphicData>
        </a:graphic>
      </wp:inline>
    </w:drawing>
    </w:r>
    </w:p>
    <w:p>
    <w:r>
    <w:drawing>
      <wp:inline distT="0" distB="0" distL="0" distR="0">
        <wp:extent cx="2381250" cy="952500"/>
        <wp:effectExtent l="0" t="0" r="0" b="0"/>
        <wp:docPr id="2" name="Picture 2"/>
        <wp:cNvGraphicFramePr>
          <a:graphicFrameLocks noChangeAspect="1"/>
        </wp:cNvGraphicFramePr>
        <a:graphic>
          <a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture">
            <pic:pic>
              <pic:nvPicPr>
                <pic:cNvPr id="2" title="" name="image.jpg"/>
                <pic:cNvPicPr/>
              </pic:nvPicPr>
              <pic:blipFill>
                <a:blip r:embed="rId9">
                  <a:extLst>
                    <a:ext uri="{28A0092B-C50C-407E-A947-70E740481C1C}">
                      <a14:useLocalDpi val="0"/>
                    </a:ext>
                  </a:extLst>
                </a:blip>
                <a:stretch>
                  <a:fillRect/>
                </a:stretch>
              </pic:blipFill>
              <pic:spPr>
                <a:xfrm>
                  <a:off x="0" y="0"/>
                  <a:ext cx="2381250" cy="952500"/>
                </a:xfrm>
                <a:prstGeom prst="rect">
                  <a:avLst/>
                </a:prstGeom>
              </pic:spPr>
            </pic:pic>
          </a:graphicData>
        </a:graphic>
      </wp:inline>
    </w:drawing>
    </w:r>
    </w:p>
    <w:p>
    <w:r>
    <w:drawing>
      <wp:inline distT="0" distB="0" distL="0" distR="0">
        <wp:extent cx="1428750" cy="952500"/>
        <wp:effectExtent l="0" t="0" r="0" b="0"/>
        <wp:docPr id="3" name="Picture 3"/>
        <wp:cNvGraphicFramePr>
          <a:graphicFrameLocks noChangeAspect="1"/>
        </wp:cNvGraphicFramePr>
        <a:graphic>
          <a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture">
            <pic:pic>
              <pic:nvPicPr>
                <pic:cNvPr id="3" title="" name="150x100.png"/>
                <pic:cNvPicPr/>
              </pic:nvPicPr>
              <pic:blipFill>
                <a:blip r:embed="rId10">
                  <a:extLst>
                    <a:ext uri="{28A0092B-C50C-407E-A947-70E740481C1C}">
                      <a14:useLocalDpi val="0"/>
                    </a:ext>
                  </a:extLst>
                </a:blip>
                <a:stretch>
                  <a:fillRect/>
                </a:stretch>
              </pic:blipFill>
              <pic:spPr>
                <a:xfrm>
                  <a:off x="0" y="0"/>
                  <a:ext cx="1428750" cy="952500"/>
                </a:xfrm>
                <a:prstGeom prst="rect">
                  <a:avLst/>
                </a:prstGeom>
              </pic:spPr>
            </pic:pic>
          </a:graphicData>
        </a:graphic>
      </wp:inline>
    </w:drawing>
    </w:r>
    </w:p>
    <w:p>
    <w:r>
    <w:drawing>
      <wp:inline distT="0" distB="0" distL="0" distR="0">
        <wp:extent cx="2381250" cy="1428750"/>
        <wp:effectExtent l="0" t="0" r="0" b="0"/>
        <wp:docPr id="4" name="Picture 4"/>
        <wp:cNvGraphicFramePr>
          <a:graphicFrameLocks noChangeAspect="1"/>
        </wp:cNvGraphicFramePr>
        <a:graphic>
          <a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture">
            <pic:pic>
              <pic:nvPicPr>
                <pic:cNvPr id="4" title="" name="250x150.png"/>
                <pic:cNvPicPr/>
              </pic:nvPicPr>
              <pic:blipFill>
                <a:blip r:embed="rId11">
                  <a:extLst>
                    <a:ext uri="{28A0092B-C50C-407E-A947-70E740481C1C}">
                      <a14:useLocalDpi val="0"/>
                    </a:ext>
                  </a:extLst>
                </a:blip>
                <a:stretch>
                  <a:fillRect/>
                </a:stretch>
              </pic:blipFill>
              <pic:spPr>
                <a:xfrm>
                  <a:off x="0" y="0"/>
                  <a:ext cx="2381250" cy="1428750"/>
                </a:xfrm>
                <a:prstGeom prst="rect">
                  <a:avLst/>
                </a:prstGeom>
              </pic:spPr>
            </pic:pic>
          </a:graphicData>
        </a:graphic>
      </wp:inline>
    </w:drawing>
    </w:r>
    </w:p>
    <w:p>
    <w:r>
    <w:drawing>
      <wp:inline distT="0" distB="0" distL="0" distR="0">
        <wp:extent cx="1428750" cy="1428750"/>
        <wp:effectExtent l="0" t="0" r="0" b="0"/>
        <wp:docPr id="5" name="Picture 5"/>
        <wp:cNvGraphicFramePr>
          <a:graphicFrameLocks noChangeAspect="1"/>
        </wp:cNvGraphicFramePr>
        <a:graphic>
          <a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture">
            <pic:pic>
              <pic:nvPicPr>
                <pic:cNvPr id="5" title="" name="150x150.png"/>
                <pic:cNvPicPr/>
              </pic:nvPicPr>
              <pic:blipFill>
                <a:blip r:embed="rId12">
                  <a:extLst>
                    <a:ext uri="{28A0092B-C50C-407E-A947-70E740481C1C}">
                      <a14:useLocalDpi val="0"/>
                    </a:ext>
                  </a:extLst>
                </a:blip>
                <a:stretch>
                  <a:fillRect/>
                </a:stretch>
              </pic:blipFill>
              <pic:spPr>
                <a:xfrm>
                  <a:off x="0" y="0"/>
                  <a:ext cx="1428750" cy="1428750"/>
                </a:xfrm>
                <a:prstGeom prst="rect">
                  <a:avLst/>
                </a:prstGeom>
              </pic:spPr>
            </pic:pic>
          </a:graphicData>
        </a:graphic>
      </wp:inline>
    </w:drawing>
    </w:r>
    </w:p>
    <w:p>
    <w:r>
    <w:drawing>
      <wp:inline distT="0" distB="0" distL="0" distR="0">
        <wp:extent cx="1428750" cy="1428750"/>
        <wp:effectExtent l="0" t="0" r="0" b="0"/>
        <wp:docPr id="6" name="Picture 6"/>
        <wp:cNvGraphicFramePr>
          <a:graphicFrameLocks noChangeAspect="1"/>
        </wp:cNvGraphicFramePr>
        <a:graphic>
          <a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture">
            <pic:pic>
              <pic:nvPicPr>
                <pic:cNvPr id="6" title="" name="150x150.png"/>
                <pic:cNvPicPr/>
              </pic:nvPicPr>
              <pic:blipFill>
                <a:blip r:embed="rId13">
                  <a:extLst>
                    <a:ext uri="{28A0092B-C50C-407E-A947-70E740481C1C}">
                      <a14:useLocalDpi val="0"/>
                    </a:ext>
                  </a:extLst>
                </a:blip>
                <a:stretch>
                  <a:fillRect/>
                </a:stretch>
              </pic:blipFill>
              <pic:spPr>
                <a:xfrm>
                  <a:off x="0" y="0"/>
                  <a:ext cx="1428750" cy="1428750"/>
                </a:xfrm>
                <a:prstGeom prst="rect">
                  <a:avLst/>
                </a:prstGeom>
              </pic:spPr>
            </pic:pic>
          </a:graphicData>
        </a:graphic>
      </wp:inline>
    </w:drawing>
    </w:r>
    </w:p>
    <w:p/>
    <w:p/>
    <w:p/>
    EOL

    compare_resulting_wordml_with_expected(html, expected_wordml.strip)
  end

  it "generates correct relations" do
    html = <<-EOL
  <!DOCTYPE html>
  <html>
  <head></head>
  <body>
    <p><a href="http://somelink.com">Link text.</a></p>
    <p><img src="http://placehold.it/350x150.gif" style="width:350px;height:150px"></p>
    <p><a href="http://someotherlink2.com">Other link text 2.</a></p>
    <p><img src="http://placehold.it/400x250.png" data-filename="placeholder.png" style="width:450px;height:250px"></p>
    <p><img src="http://placehold.it/400x250.jpg" style="width:400px;height:250px"></p>
  </body>
  </html>
    EOL
    expected_relations_xml = <<-EOL
  <Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
    <Relationship Id="rId3" Type="http://schemas.microsoft.com/office/2007/relationships/stylesWithEffects" Target="stylesWithEffects.xml"/>
    <Relationship Id="rId4" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/settings" Target="settings.xml"/>
    <Relationship Id="rId5" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/webSettings" Target="webSettings.xml"/>
    <Relationship Id="rId6" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/fontTable" Target="fontTable.xml"/>
    <Relationship Id="rId7" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/theme" Target="theme/theme1.xml"/>
    <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/numbering" Target="numbering.xml"/>
    <Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>
    <Relationship Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/hyperlink" Target="http://somelink.com" TargetMode="External" Id="rId8"/>
    <Relationship Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="media/image1.gif" Id="rId9"/>
    <Relationship Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/hyperlink" Target="http://someotherlink2.com" TargetMode="External" Id="rId10"/>
    <Relationship Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="media/image2.png" Id="rId11"/>
    <Relationship Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="media/image3.jpg" Id="rId12"/>
  </Relationships>
    EOL
    compare_relations_xml(html, expected_relations_xml)
  end

  describe "wrapping" do
    def drawing(img_attributes)
      html = %(<html><body><p><img src="https://placehold.it/250x100.png" #{img_attributes}>Text</p></body></html>)
      source = Nokogiri::HTML(html)
      wordml = Htmltoword::Document.new(template_file(nil)).transform_doc_xml(source)
      Nokogiri::XML(wordml).remove_namespaces!.at_xpath('//r/drawing')
    end

    let(:size) { 'style="width:250px;height:100px"' }

    it "keeps images inline by default and for unknown values" do
      expect(drawing(size).at_xpath('inline')).not_to be_nil
      expect(drawing(%(data-wrap="bogus" #{size})).at_xpath('inline')).not_to be_nil
    end

    {
      'square' => 'wrapSquare',
      'tight' => 'wrapTight',
      'through' => 'wrapThrough',
      'top-and-bottom' => 'wrapTopAndBottom',
      'behind' => 'wrapNone',
      'in-front' => 'wrapNone'
    }.each do |wrap, element|
      it "anchors the image with #{element} for data-wrap=\"#{wrap}\"" do
        anchor = drawing(%(data-wrap="#{wrap}" #{size})).at_xpath('anchor')
        expect(anchor).not_to be_nil
        expect(anchor.at_xpath(element)).not_to be_nil
        expect(anchor['behindDoc']).to eq(wrap == 'behind' ? '1' : '0')
        # Children must follow the schema's order
        expect(anchor.element_children.map(&:name)).to eq(
          %W[simplePos positionH positionV extent effectExtent #{element} docPr cNvGraphicFramePr graphic]
        )
      end
    end

    it "gives tight and through wrapping the required wrap polygon" do
      expect(drawing(%(data-wrap="tight" #{size})).at_xpath('anchor/wrapTight/wrapPolygon/start')).not_to be_nil
      expect(drawing(%(data-wrap="through" #{size})).at_xpath('anchor/wrapThrough/wrapPolygon/start')).not_to be_nil
    end

    it "aligns the image with data-align" do
      anchor = drawing(%(data-wrap="square" data-align="Center" #{size})).at_xpath('anchor')
      expect(anchor.at_xpath('positionH/align').text).to eq 'center'
      expect(anchor.at_xpath('positionH')['relativeFrom']).to eq 'column'
    end

    it "wraps square on the float's side for a css float" do
      anchor = drawing('style="float: Right; width:250px; height:100px"').at_xpath('anchor')
      expect(anchor.at_xpath('wrapSquare')).not_to be_nil
      expect(anchor.at_xpath('positionH/align').text).to eq 'right'

      anchor = drawing('style="float:left;width:250px;height:100px"').at_xpath('anchor')
      expect(anchor.at_xpath('positionH/align').text).to eq 'left'
    end

    it "lets data-wrap override a css float" do
      anchor = drawing('data-wrap="behind" style="float:right;width:250px;height:100px"').at_xpath('anchor')
      expect(anchor.at_xpath('wrapNone')).not_to be_nil
      expect(anchor.at_xpath('positionH/align').text).to eq 'right'
      expect(drawing('data-wrap="inline" style="float:right;width:250px;height:100px"').at_xpath('inline')).not_to be_nil
    end
  end

  describe "sizes" do
    def extents(style)
      html = %(<html><body><p><img src="https://placehold.it/250x100.png" style="#{style}"></p></body></html>)
      wordml = Htmltoword::Document.new(template_file(nil)).transform_doc_xml(Nokogiri::HTML(html))
      Nokogiri::XML(wordml).remove_namespaces!.xpath('//extent | //xfrm/ext').map { |node| [node['cx'], node['cy']] }
    end

    # Word rejects a drawing whose size isn't a whole number of EMUs
    it "rounds sizes to whole EMUs" do
      # 1.1em is 167013.69... EMUs, 10.00001px is 95250.09525 EMUs
      expect(extents('width:1.1em;height:10.00001px')).to eq([%w[167014 95250]] * 2)
    end

    it "converts px at 96 per inch" do
      expect(extents('width:96px;height:32.6px')).to eq([%w[914400 310515]] * 2)
    end

    it "accepts cm, mm, in and pt" do
      expect(extents('width:0.92cm;height:5mm')).to eq([%w[331200 180000]] * 2)
      expect(extents('width:1in;height:12pt')).to eq([%w[914400 152400]] * 2)
    end

    # Htmltoword::Document gives it the other one from the image's proportions when it can read the image
    it "makes an image square when it gives only its width or its height" do
      expect(extents('width:96px')).to eq([%w[914400 914400]] * 2)
      expect(extents('height:1in')).to eq([%w[914400 914400]] * 2)
    end

    it "names the value and the image when a unit is not recognized" do
      expect { extents('width:100;height:10px') }.to raise_error(RuntimeError, /Unrecognized unit of measure: '' in width '100'.*\n  element: <img src="https:\/\/placehold.it\/250x100.png" style="width:100;height:10px">/m)
    end
  end
end
