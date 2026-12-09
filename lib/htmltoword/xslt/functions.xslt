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
                xmlns:exsl="http://exslt.org/common"
                version="1.0"
                exclude-result-prefixes="java msxsl ext w o v WX aml w10 exsl"
                extension-element-prefixes="func">

  <!-- support function to return substring-before or everything -->
  <func:function name="func:substring-before-if-contains">
    <xsl:param name="arg"/>
    <xsl:param name="delim"/>
    <func:result>
      <xsl:choose>
        <xsl:when test="contains($arg, $delim)">
          <xsl:value-of select="substring-before($arg, $delim)"/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:value-of select="$arg"/>
        </xsl:otherwise>
      </xsl:choose>
    </func:result>
  </func:function>

  <xsl:template name="colored-text">
    <xsl:if test="string-length(./@data-color) > 0">
      <xsl:comment> Add font colouring to element </xsl:comment>
      <xsl:variable name="color">
        <xsl:choose>
          <xsl:when test="./@data-color='pink'">magenta</xsl:when>
          <xsl:when test="./@data-color='blue'">cyan</xsl:when>
          <xsl:when test="./@data-color='orange'">darkYellow</xsl:when>
          <xsl:otherwise><xsl:value-of select="./@data-color"/></xsl:otherwise>
        </xsl:choose>
      </xsl:variable>
      <w:color w:val="{$color}"/>
    </xsl:if>
  </xsl:template>

  <!--
    Font sizes. FontSizeHelper puts an element's font-size, in half-points, in data-font-size-half-points. Text
    takes the size of the nearest element with one, its own included, so an inner size overrides an outer one.
  -->
  <xsl:template name="font-size">
    <xsl:variable name="size" select="ancestor-or-self::*[@data-font-size-half-points][1]/@data-font-size-half-points"/>
    <xsl:if test="$size">
      <w:sz w:val="{$size}"/>
      <w:szCs w:val="{$size}"/>
    </xsl:if>
  </xsl:template>

  <!-- A w:rPr with only the font size, for runs that have no other properties -->
  <xsl:template name="font-size-run-properties">
    <xsl:if test="ancestor-or-self::*[@data-font-size-half-points]">
      <w:rPr>
        <xsl:call-template name="font-size"/>
      </w:rPr>
    </xsl:if>
  </xsl:template>

  <!-- The w:rPr of the paragraph mark, for the end of a w:pPr: the empty mark at the end of the paragraph
       otherwise keeps the style's size, and with it a taller last line -->
  <xsl:template name="paragraph-mark-properties">
    <xsl:call-template name="font-size-run-properties"/>
  </xsl:template>

  <!-- A w:pPr with only the paragraph mark's size, for paragraphs that have no other properties -->
  <xsl:template name="font-size-paragraph-properties">
    <xsl:if test="ancestor-or-self::*[@data-font-size-half-points]">
      <w:pPr>
        <xsl:call-template name="paragraph-mark-properties"/>
      </w:pPr>
    </xsl:if>
  </xsl:template>

  <!-- The children CT_RPr puts before w:sz -->
  <xsl:variable name="run-properties-before-size"
                select="'|rStyle|rFonts|b|bCs|i|iCs|caps|smallCaps|strike|dstrike|outline|shadow|emboss|imprint|noProof|snapToGrid|vanish|webHidden|color|spacing|w|kern|position|'"/>

  <!-- run-properties, a w:rPr, with the font size added in the place CT_RPr requires -->
  <xsl:template name="sized-run-properties">
    <xsl:param name="run-properties"/>
    <xsl:choose>
      <xsl:when test="ancestor-or-self::*[@data-font-size-half-points]">
        <xsl:variable name="properties" select="exsl:node-set($run-properties)/w:rPr/*[not(self::w:sz or self::w:szCs)]"/>
        <w:rPr>
          <xsl:copy-of select="$properties[contains($run-properties-before-size, concat('|', local-name(), '|'))]"/>
          <xsl:call-template name="font-size"/>
          <xsl:copy-of select="$properties[not(contains($run-properties-before-size, concat('|', local-name(), '|')))]"/>
        </w:rPr>
      </xsl:when>
      <xsl:otherwise>
        <xsl:copy-of select="$run-properties"/>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- template as function used to return the relationship id of the element (currently links or images) -->
  <xsl:template name="relationship-id">rId<xsl:value-of select="count(preceding::a[starts-with(@href, 'http://') or starts-with(@href, 'https://')])+count(preceding::img)+8"/></xsl:template>
</xsl:stylesheet>
