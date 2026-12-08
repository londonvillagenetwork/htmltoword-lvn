<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"
                xmlns:o="urn:schemas-microsoft-com:office:office"
                xmlns:v="urn:schemas-microsoft-com:vml"
                xmlns:WX="http://schemas.microsoft.com/office/word/2003/auxHint"
                xmlns:aml="http://schemas.microsoft.com/aml/2001/core"
                xmlns:w10="urn:schemas-microsoft-com:office:word"
                xmlns:pkg="http://schemas.microsoft.com/office/2006/xmlPackage"
                xmlns:msxsl="urn:schemas-microsoft-com:xslt"
                xmlns:ext="http://www.xmllab.net/wordml2html/ext"
                xmlns:java="http://xml.apache.org/xalan/java"
                xmlns:str="http://exslt.org/strings"
                xmlns:func="http://exslt.org/functions"
                xmlns:fn="http://www.w3.org/2005/xpath-functions"
                version="1.0"
                exclude-result-prefixes="java msxsl ext w o v WX aml w10"
                extension-element-prefixes="func">

  <!--XSLT support for tables -->

  <!--
    Full width tables per default. Document#layout_tables (TableLayoutHelper) adds the sizes in twips:
    data-grid and data-table-width when cells set data-width or the table is placed against the page.
  -->
  <xsl:template match="table">
    <xsl:variable name="on-page" select="@data-position = 'page-top' or @data-position = 'page-bottom'"/>
    <w:tbl>
      <w:tblPr>
        <w:tblStyle w:val="TableGrid"/>
        <xsl:if test="$on-page">
          <!-- Floating against the page's edges, so the margins and the header distance don't apply.
               Text wraps around a floating table, but nothing else in the header reaches the page edge. -->
          <w:tblpPr w:leftFromText="0" w:rightFromText="0" w:topFromText="0" w:bottomFromText="0"
                    w:vertAnchor="page" w:horzAnchor="page" w:tblpX="0" w:tblpY="0">
            <xsl:if test="@data-position = 'page-bottom'">
              <xsl:attribute name="w:tblpYSpec">bottom</xsl:attribute>
            </xsl:if>
          </w:tblpPr>
          <w:tblOverlap w:val="overlap"/>
        </xsl:if>
        <xsl:choose>
          <xsl:when test="@data-table-width">
            <w:tblW w:w="{@data-table-width}" w:type="dxa"/>
          </xsl:when>
          <xsl:otherwise>
            <w:tblW w:w="5000" w:type="pct"/>
          </xsl:otherwise>
        </xsl:choose>
        <xsl:call-template name="tableborders"/>
        <xsl:if test="@data-grid">
          <w:tblLayout w:type="fixed"/>
        </xsl:if>
        <xsl:if test="$on-page">
          <!-- Otherwise the cells' left and right margins leave white gaps at the page's edges -->
          <w:tblCellMar>
            <w:top w:w="0" w:type="dxa"/>
            <w:left w:w="0" w:type="dxa"/>
            <w:bottom w:w="0" w:type="dxa"/>
            <w:right w:w="0" w:type="dxa"/>
          </w:tblCellMar>
        </xsl:if>
        <w:tblLook w:val="0600" w:firstRow="0" w:lastRow="0" w:firstColumn="0" w:lastColumn="0" w:noHBand="1" w:noVBand="1"/>
      </w:tblPr>
      <xsl:if test="@data-grid">
        <w:tblGrid>
          <xsl:for-each select="str:tokenize(@data-grid, ' ')">
            <w:gridCol w:w="{.}"/>
          </xsl:for-each>
        </w:tblGrid>
      </xsl:if>
      <xsl:apply-templates />
    </w:tbl>
  </xsl:template>

  <xsl:template match="tbody">
    <xsl:apply-templates />
  </xsl:template>

  <xsl:template match="thead">
    <xsl:choose>
      <xsl:when test="count(./tr) = 0">
        <w:tr><xsl:apply-templates /></w:tr>
      </xsl:when>
      <xsl:otherwise>
        <xsl:apply-templates />
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- Rows without text are left out, unless something in them shows: a height, a fill, borders or an image.
       A row with merged cells is kept, so that the merge isn't broken. -->
  <xsl:template match="tr">
    <xsl:if test="string-length(.) > 0 or @data-height-twips or descendant::img
                  or *[self::td or self::th][contains(@class, 'ms-fill-') or contains(@class, 'ms-border-') or @data-v-merge]">
      <w:tr>
        <xsl:if test="@data-height-twips">
          <w:trPr>
            <w:trHeight w:val="{@data-height-twips}" w:hRule="exact"/>
          </w:trPr>
        </xsl:if>
        <xsl:apply-templates />
      </w:tr>
    </xsl:if>
  </xsl:template>

  <xsl:template match="th">
    <w:tc>
      <xsl:call-template name="table-cell-properties"/>
      <xsl:choose>
        <xsl:when test="../@data-height-twips and count(*|text()) = 0">
          <xsl:call-template name="compact-paragraph"/>
        </xsl:when>
        <xsl:when test="@data-v-merge = 'continue'">
          <!-- Continues the merged cell above: TableLayoutHelper made it, without content -->
          <w:p>
            <xsl:call-template name="font-size-paragraph-properties"/>
          </w:p>
        </xsl:when>
        <xsl:otherwise>
          <w:p>
            <xsl:call-template name="font-size-paragraph-properties"/>
            <xsl:call-template name="text-runs">
              <xsl:with-param name="run-properties">
                <w:rPr>
                  <w:b />
                </w:rPr>
              </xsl:with-param>
            </xsl:call-template>
          </w:p>
        </xsl:otherwise>
      </xsl:choose>
    </w:tc>
  </xsl:template>

  <xsl:template match="td">
    <w:tc>
      <xsl:call-template name="table-cell-properties"/>
      <xsl:choose>
        <xsl:when test="../@data-height-twips and count(*|text()) = 0">
          <xsl:call-template name="compact-paragraph"/>
        </xsl:when>
        <xsl:when test="@data-v-merge = 'continue'">
          <!-- Continues the merged cell above: TableLayoutHelper made it, without content -->
          <w:p>
            <xsl:call-template name="font-size-paragraph-properties"/>
          </w:p>
        </xsl:when>
        <xsl:otherwise>
          <xsl:call-template name="block">
            <xsl:with-param name="current" select="." />
            <xsl:with-param name="class" select="@class" />
            <xsl:with-param name="style" select="@style" />
          </xsl:call-template>
        </xsl:otherwise>
      </xsl:choose>
    </w:tc>
  </xsl:template>

  <!-- A cell needs a paragraph. In a row of exact height an empty one is made as small as it can be, so
       it fits in rows less than a line high (Word clips it either way) -->
  <xsl:template name="compact-paragraph">
    <w:p>
      <w:pPr>
        <w:spacing w:before="0" w:after="0" w:line="240" w:lineRule="auto"/>
        <w:rPr>
          <w:sz w:val="2"/>
          <w:szCs w:val="2"/>
        </w:rPr>
      </w:pPr>
    </w:p>
  </xsl:template>

  <xsl:template name="block">
    <xsl:param name="current" />
    <xsl:param name="class" />
    <xsl:param name="style" />
    <xsl:if test="count($current/*|$current/text()) = 0">
      <w:p/>
    </xsl:if>
    <xsl:for-each select="$current/*|$current/text()">
      <xsl:choose>
        <xsl:when test="name(.) = 'table'">
          <xsl:apply-templates select="." />
          <w:p/>
        </xsl:when>
        <xsl:when test="contains('|p|h1|h2|h3|h4|h5|h6|ul|ol|', concat('|', name(.), '|'))">
          <xsl:apply-templates select="." />
        </xsl:when>
        <xsl:when test="descendant::table|descendant::p|descendant::h1|descendant::h2|descendant::h3|descendant::h4|descendant::h5|descendant::h6|descendant::li">
          <xsl:call-template name="block">
            <xsl:with-param name="current" select="."/>
          </xsl:call-template>
        </xsl:when>
        <xsl:otherwise>
          <w:p>
            <xsl:call-template name="text-alignment">
              <xsl:with-param name="class" select="$class" />
              <xsl:with-param name="style" select="$style" />
            </xsl:call-template>
            <xsl:apply-templates select="." />
          </w:p>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:for-each>
  </xsl:template>

  <xsl:template name="tableborders">
    <xsl:variable name="border">
      <xsl:choose>
        <xsl:when test="contains(concat(' ', @class, ' '), ' table-bordered ')">6</xsl:when>
        <xsl:when test="not(@border)">0</xsl:when>
        <xsl:otherwise><xsl:value-of select="./@border * 6"/></xsl:otherwise>
      </xsl:choose>
    </xsl:variable>
    <xsl:variable name="bordertype">
      <xsl:choose>
        <xsl:when test="$border=0">none</xsl:when>
        <xsl:otherwise>single</xsl:otherwise>
      </xsl:choose>
    </xsl:variable>
    <w:tblBorders>
      <w:top w:val="{$bordertype}" w:sz="{$border}" w:space="0" w:color="auto"/>
      <w:left w:val="{$bordertype}" w:sz="{$border}" w:space="0" w:color="auto"/>
      <w:bottom w:val="{$bordertype}" w:sz="{$border}" w:space="0" w:color="auto"/>
      <w:right w:val="{$bordertype}" w:sz="{$border}" w:space="0" w:color="auto"/>
      <w:insideH w:val="{$bordertype}" w:sz="{$border}" w:space="0" w:color="auto"/>
      <w:insideV w:val="{$bordertype}" w:sz="{$border}" w:space="0" w:color="auto"/>
    </w:tblBorders>
  </xsl:template>

  <!-- Children in the order CT_TcPr requires: tcW, gridSpan, vMerge, tcBorders, shd, vAlign. TableLayoutHelper
       adds data-v-merge (rowspans) and data-v-align. -->
  <xsl:template name="table-cell-properties">
    <w:tcPr>
      <xsl:if test="@data-cell-width">
        <w:tcW w:w="{@data-cell-width}" w:type="dxa"/>
      </xsl:if>
      <xsl:if test="@colspan &gt; 1">
        <w:gridSpan w:val="{@colspan}"/>
      </xsl:if>
      <xsl:choose>
        <xsl:when test="@data-v-merge = 'restart'">
          <w:vMerge w:val="restart"/>
        </xsl:when>
        <xsl:when test="@data-v-merge = 'continue'">
          <w:vMerge/>
        </xsl:when>
      </xsl:choose>
      <xsl:if test="contains(@class, 'ms-border-')">
        <w:tcBorders>
          <xsl:for-each select="str:tokenize(@class, ' ')">
            <xsl:call-template name="define-border">
              <xsl:with-param name="class" select="." />
            </xsl:call-template>
          </xsl:for-each>
        </w:tcBorders>
      </xsl:if>
      <xsl:if test="contains(@class, 'ms-fill-')">
        <xsl:variable name="cell-bg" select="str:tokenize(substring-after(@class, 'ms-fill-'), ' ')[1]"/>
        <w:shd w:val="clear" w:color="auto" w:fill="{$cell-bg}" />
      </xsl:if>
      <xsl:if test="@data-v-align = 'top' or @data-v-align = 'center' or @data-v-align = 'bottom'">
        <w:vAlign w:val="{@data-v-align}"/>
      </xsl:if>
    </w:tcPr>
  </xsl:template>

  <xsl:template name="define-border">
    <xsl:param name="class" />
    <xsl:if test="contains($class, 'ms-border-')">
      <xsl:variable name="border" select="substring-after($class, 'ms-border-')"/>
      <xsl:variable name="border-properties" select="str:tokenize($border, '-')"/>
      <xsl:variable name="border-location" select="$border-properties[1]" />
      <xsl:variable name="border-value" select="$border-properties[2]" />
      <xsl:variable name="border-color">
        <xsl:choose>
          <xsl:when test="string-length($border-properties[3]) > 0"><xsl:value-of select="$border-properties[3]"/></xsl:when>
          <xsl:otherwise>000000</xsl:otherwise>
        </xsl:choose>
      </xsl:variable>
      <xsl:variable name="border-size">
        <xsl:choose>
          <xsl:when test="string-length($border-properties[4]) > 0"><xsl:value-of select="$border-properties[4] * 6"/></xsl:when>
          <xsl:otherwise>6</xsl:otherwise>
        </xsl:choose>
      </xsl:variable>
      <xsl:element name="w:{$border-location}">
        <xsl:attribute name="w:val"><xsl:value-of select="$border-value" /></xsl:attribute>
        <xsl:attribute name="w:sz"><xsl:value-of select="$border-size" /></xsl:attribute>
        <xsl:attribute name="w:space">0</xsl:attribute>
        <xsl:attribute name="w:color"><xsl:value-of select="$border-color" /></xsl:attribute>
      </xsl:element>
    </xsl:if>
  </xsl:template>


</xsl:stylesheet>
