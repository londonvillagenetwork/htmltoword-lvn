<xsl:stylesheet xmlns:wpc="http://schemas.microsoft.com/office/word/2010/wordprocessingCanvas"
                xmlns:mo="http://schemas.microsoft.com/office/mac/office/2008/main"
                xmlns:mc="http://schemas.openxmlformats.org/markup-compatibility/2006"
                xmlns:mv="urn:schemas-microsoft-com:mac:vml"
                xmlns:o="urn:schemas-microsoft-com:office:office"
                xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"
                xmlns:m="http://schemas.openxmlformats.org/officeDocument/2006/math"
                xmlns:v="urn:schemas-microsoft-com:vml"
                xmlns:wp14="http://schemas.microsoft.com/office/word/2010/wordprocessingDrawing"
                xmlns:wp="http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing"
                xmlns:w10="urn:schemas-microsoft-com:office:word"
                xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"
                xmlns:w14="http://schemas.microsoft.com/office/word/2010/wordml"
                xmlns:w15="http://schemas.microsoft.com/office/word/2012/wordml"
                xmlns:wpg="http://schemas.microsoft.com/office/word/2010/wordprocessingGroup"
                xmlns:wpi="http://schemas.microsoft.com/office/word/2010/wordprocessingInk"
                xmlns:wne="http://schemas.microsoft.com/office/word/2006/wordml"
                xmlns:wps="http://schemas.microsoft.com/office/word/2010/wordprocessingShape"
                xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main"
                xmlns:a14="http://schemas.microsoft.com/office/drawing/2010/main"
                xmlns:pic="http://schemas.openxmlformats.org/drawingml/2006/picture"
                xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:WX="http://schemas.microsoft.com/office/word/2003/auxHint"
                xmlns:aml="http://schemas.microsoft.com/aml/2001/core"
                xmlns:pkg="http://schemas.microsoft.com/office/2006/xmlPackage"
                xmlns:msxsl="urn:schemas-microsoft-com:xslt"
                xmlns:ext="http://www.xmllab.net/wordml2html/ext"
                xmlns:java="http://xml.apache.org/xalan/java"
                xmlns:str="http://exslt.org/strings"
                xmlns:func="http://exslt.org/functions"
                xmlns:fn="http://www.w3.org/2005/xpath-functions"
                mc:Ignorable="w14 w15 wp14 a14"
                version="1.0"
                exclude-result-prefixes="java msxsl ext w o v WX aml w10"
                extension-element-prefixes="func">

  <xsl:include href="./image_functions.xslt"/>

  <xsl:template match="img|body/img" name="image">
    <xsl:choose>
      <xsl:when test="not(@data-width) and not(@data-height) and not(contains(@style, 'width')) and not(contains(@style, 'height'))">
        <!-- Do not transfor images unless width and height are correctly specified -->
      </xsl:when>
      <xsl:otherwise>
        <xsl:variable name="style" select="translate(@style, 'ABCDEFGHIJKLMNOPQRSTUVWXYZ ', 'abcdefghijklmnopqrstuvwxyz')"/>
        <xsl:variable name="wrap">
          <xsl:call-template name="image-wrap">
            <xsl:with-param name="style" select="$style"/>
          </xsl:call-template>
        </xsl:variable>
        <!-- A drawing is run content: it is only valid (and rendered) inside a w:r -->
        <w:r>
          <w:drawing>
            <xsl:choose>
              <xsl:when test="$wrap = 'inline'">
                <wp:inline distT="0" distB="0" distL="0" distR="0">
                  <wp:extent>
                    <xsl:call-template name="image-dimension-attributes"/>
                  </wp:extent>
                  <wp:effectExtent l="0" t="0" r="0" b="0"/>
                  <xsl:call-template name="image-picture"/>
                </wp:inline>
              </xsl:when>
              <xsl:otherwise>
                <xsl:call-template name="image-anchor">
                  <xsl:with-param name="style" select="$style"/>
                  <xsl:with-param name="wrap" select="$wrap"/>
                </xsl:call-template>
              </xsl:otherwise>
            </xsl:choose>
          </w:drawing>
        </w:r>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- docPr, frame properties and the picture itself, shared by inline and anchored (wrapped) images -->
  <xsl:template name="image-picture">
    <wp:docPr>
      <xsl:attribute name="id"><xsl:value-of select="count(preceding::img)+1" /></xsl:attribute>
      <xsl:attribute name="name">Picture <xsl:value-of select="count(preceding::img)+1" /></xsl:attribute>
    </wp:docPr>
    <wp:cNvGraphicFramePr>
      <a:graphicFrameLocks noChangeAspect="1"/>
    </wp:cNvGraphicFramePr>
    <a:graphic>
      <a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture">
        <pic:pic>
          <pic:nvPicPr>
            <pic:cNvPr>
              <xsl:attribute name="id"><xsl:value-of select="count(preceding::img)+1" /></xsl:attribute>
              <xsl:attribute name="title"><xsl:value-of select="@alt" /></xsl:attribute>
              <xsl:attribute name="name"><xsl:call-template name="image-name">
                <xsl:with-param name="source" select="@src"/>
                <xsl:with-param name="data-filename" select="@data-filename"/>
              </xsl:call-template></xsl:attribute>
            </pic:cNvPr>
            <pic:cNvPicPr/>
          </pic:nvPicPr>
          <pic:blipFill>
            <a:blip>
              <xsl:attribute name="r:embed"><xsl:call-template name="relationship-id"/></xsl:attribute>
              <a:extLst>
                <a:ext uri="{{28A0092B-C50C-407E-A947-70E740481C1C}}">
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
              <a:ext>
                <xsl:call-template name="image-dimension-attributes"/>
              </a:ext>
            </a:xfrm>
            <a:prstGeom prst="rect">
              <a:avLst/>
            </a:prstGeom>
          </pic:spPr>
        </pic:pic>
      </a:graphicData>
    </a:graphic>
  </xsl:template>

  <!--
    How text wraps around the image, set with data-wrap:
      inline (default)  the image sits in the line of text
      square            text wraps around the image's bounding box
      tight             text wraps closely around the image
      through           like tight, and text can fill open areas of the image
      top-and-bottom    text above and below the image only
      behind            the image is behind the text
      in-front          the image is in front of the text
    A css float:left or float:right without data-wrap means square.
    Unknown values fall back to inline.
  -->
  <xsl:template name="image-wrap">
    <xsl:param name="style"/>
    <xsl:variable name="data-wrap" select="translate(normalize-space(@data-wrap), 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'abcdefghijklmnopqrstuvwxyz')"/>
    <xsl:choose>
      <xsl:when test="$data-wrap = 'square' or $data-wrap = 'tight' or $data-wrap = 'through' or $data-wrap = 'top-and-bottom' or $data-wrap = 'behind' or $data-wrap = 'in-front' or $data-wrap = 'inline'">
        <xsl:value-of select="$data-wrap"/>
      </xsl:when>
      <xsl:when test="contains($style, 'float:left') or contains($style, 'float:right')">square</xsl:when>
      <xsl:otherwise>inline</xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!--
    A wrapped image is anchored to its paragraph, at the paragraph's top, and placed horizontally in the column
    with data-align (left, center or right). Without data-align a css float:right means right, otherwise left.
  -->
  <xsl:template name="image-anchor">
    <xsl:param name="style"/>
    <xsl:param name="wrap"/>
    <xsl:variable name="data-align" select="translate(normalize-space(@data-align), 'ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'abcdefghijklmnopqrstuvwxyz')"/>
    <xsl:variable name="align">
      <xsl:choose>
        <xsl:when test="$data-align = 'left' or $data-align = 'center' or $data-align = 'right'"><xsl:value-of select="$data-align"/></xsl:when>
        <xsl:when test="contains($style, 'float:right')">right</xsl:when>
        <xsl:otherwise>left</xsl:otherwise>
      </xsl:choose>
    </xsl:variable>
    <!-- Word's defaults when a picture's wrapping is changed: 0.125in between it and the text left and right -->
    <wp:anchor distT="0" distB="0" distL="114300" distR="114300" simplePos="0" locked="0" layoutInCell="1" allowOverlap="1">
      <!-- Stacking order: later images above earlier ones -->
      <xsl:attribute name="relativeHeight"><xsl:value-of select="251659264 + count(preceding::img)"/></xsl:attribute>
      <xsl:attribute name="behindDoc"><xsl:value-of select="number($wrap = 'behind')"/></xsl:attribute>
      <wp:simplePos x="0" y="0"/>
      <wp:positionH relativeFrom="column">
        <wp:align><xsl:value-of select="$align"/></wp:align>
      </wp:positionH>
      <wp:positionV relativeFrom="paragraph">
        <wp:posOffset>0</wp:posOffset>
      </wp:positionV>
      <wp:extent>
        <xsl:call-template name="image-dimension-attributes"/>
      </wp:extent>
      <wp:effectExtent l="0" t="0" r="0" b="0"/>
      <xsl:choose>
        <xsl:when test="$wrap = 'square'">
          <wp:wrapSquare wrapText="bothSides"/>
        </xsl:when>
        <xsl:when test="$wrap = 'tight'">
          <wp:wrapTight wrapText="bothSides">
            <xsl:call-template name="image-wrap-polygon"/>
          </wp:wrapTight>
        </xsl:when>
        <xsl:when test="$wrap = 'through'">
          <wp:wrapThrough wrapText="bothSides">
            <xsl:call-template name="image-wrap-polygon"/>
          </wp:wrapThrough>
        </xsl:when>
        <xsl:when test="$wrap = 'top-and-bottom'">
          <wp:wrapTopAndBottom/>
        </xsl:when>
        <xsl:otherwise>
          <wp:wrapNone/>
        </xsl:otherwise>
      </xsl:choose>
      <xsl:call-template name="image-picture"/>
    </wp:anchor>
  </xsl:template>

  <!-- Tight and through wrapping require a wrap polygon; this one is the image's outline (21600 = full size) -->
  <xsl:template name="image-wrap-polygon">
    <wp:wrapPolygon edited="0">
      <wp:start x="0" y="0"/>
      <wp:lineTo x="0" y="21600"/>
      <wp:lineTo x="21600" y="21600"/>
      <wp:lineTo x="21600" y="0"/>
      <wp:lineTo x="0" y="0"/>
    </wp:wrapPolygon>
  </xsl:template>

  <!--
    A style specifiying the width and height is required to render an image correctly in word.
    Styles can be provided either via data attributes:
    img src="pathtosomeimage" data-width="200px" data-height="250px"

    or via the html style attribute
    img src="pathtosomeimage" style="width:150px;height:200px"

    If both a style and data attributes are provided then data attributes take president.
    e.g.
    img src="pathtosomeimage" data-width="200em" style="width:150px;height:200px"
    becomes: width:200em;height:200px

    Note: All sizes must be in pixles or em
  -->
  <xsl:template name="image-dimension-attributes">
    <xsl:variable name="width">
      <xsl:call-template name="image-dimension">
        <xsl:with-param name="style" select="@style" />
        <xsl:with-param name="data-value" select="@data-width" />
        <xsl:with-param name="type" select="'width'" />
      </xsl:call-template>
    </xsl:variable>
    <xsl:variable name="height">
      <xsl:call-template name="image-dimension">
        <xsl:with-param name="style" select="@style" />
        <xsl:with-param name="data-value" select="@data-height" />
        <xsl:with-param name="type" select="'height'" />
      </xsl:call-template>
    </xsl:variable>
    <!--
      Given only one of them, Htmltoword::Document sets the other from the image's proportions when it
      can read the image; when it can't, the image is made square
    -->
    <xsl:attribute name="cx">
      <xsl:call-template name="length-in-emus">
        <xsl:with-param name="length">
          <xsl:choose>
            <xsl:when test="string-length($width) > 0"><xsl:value-of select="$width"/></xsl:when>
            <xsl:otherwise><xsl:value-of select="$height"/></xsl:otherwise>
          </xsl:choose>
        </xsl:with-param>
        <xsl:with-param name="property" select="'width'"/>
      </xsl:call-template>
    </xsl:attribute>
    <xsl:attribute name="cy">
      <xsl:call-template name="length-in-emus">
        <xsl:with-param name="length">
          <xsl:choose>
            <xsl:when test="string-length($height) > 0"><xsl:value-of select="$height"/></xsl:when>
            <xsl:otherwise><xsl:value-of select="$width"/></xsl:otherwise>
          </xsl:choose>
        </xsl:with-param>
        <xsl:with-param name="property" select="'height'"/>
      </xsl:call-template>
    </xsl:attribute>
  </xsl:template>
</xsl:stylesheet>
