<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"
                xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"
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

  <!-- template as function used to return the file extension of an image. -->
  <xsl:template name="image-extension">
    <xsl:param name="data-filename" select="." />
    <xsl:param name="source" select="." />
    <xsl:variable name="filename">
      <xsl:call-template name="image-name">
        <xsl:with-param name="source" select="$source"/>
        <xsl:with-param name="data-filename" select="$data-filename"/>
      </xsl:call-template>
    </xsl:variable>
    <xsl:value-of select="substring-after($filename,'.')"/>
  </xsl:template>

  <!-- template as function used to return the name of an image. -->
  <xsl:template name="image-name">
    <xsl:param name="data-filename" select="." />
    <xsl:param name="source" select="." />
    <xsl:choose>
      <xsl:when test="string-length($data-filename) > 0">
        <xsl:value-of select="$data-filename"/>
      </xsl:when>
      <xsl:otherwise>
        <xsl:call-template name="extract-filename-from-path">
          <xsl:with-param name="path" select="$source"/>
        </xsl:call-template>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- template as function used to extract the filename from the image source. Can't use tokenize or other functions which return a fragment tree as xpath can't process them. -->
  <xsl:template name="extract-filename-from-path">
      <xsl:param name="path" select="." />
      <xsl:choose>
        <xsl:when test="not(contains($path, '/'))">
            <xsl:value-of select="$path" />
        </xsl:when>
        <xsl:otherwise>
          <xsl:call-template name="extract-filename-from-path">
            <xsl:with-param name="path" select="substring-after($path, '/')" />
          </xsl:call-template>
        </xsl:otherwise>
      </xsl:choose>
  </xsl:template>

  <!--
    Returns the unqualified dimension from a length specification copied from:
  http://docbook.sourceforge.net/release/xsl/1.76.1/doc/lib/length-magnitude.html
   -->

  <xsl:template name="length-magnitude">
    <xsl:param name="length" select="'0pt'"></xsl:param>

    <xsl:choose>
      <xsl:when test="string-length($length) = 0"></xsl:when>
      <xsl:when test="substring($length,1,1) = '0' or substring($length,1,1) = '1'                                      or substring($length,1,1) = '2' or substring($length,1,1) = '3'                                      or substring($length,1,1) = '4' or substring($length,1,1) = '5'                                      or substring($length,1,1) = '6' or substring($length,1,1) = '7'                                      or substring($length,1,1) = '8' or substring($length,1,1) = '9'                                      or substring($length,1,1) = '.'">
        <xsl:value-of select="substring($length,1,1)"></xsl:value-of>
        <xsl:call-template name="length-magnitude">
          <xsl:with-param name="length" select="substring($length,2)"></xsl:with-param>
        </xsl:call-template>
      </xsl:when>
    </xsl:choose>
  </xsl:template>




  <!-- Convert em, px, cm, mm, in and pt sizes to EMUs. Inspired by from:
  http://docbook.sourceforge.net/release/xsl/1.76.1/doc/lib/length-in-points.html
  EMU info from:  https://startbigthinksmall.wordpress.com/2010/01/04/points-inches-and-emus-measuring-units-in-office-open-xml/
   -->
  <xsl:template name="length-in-emus">
    <xsl:param name="length" select="'0px'"/>
    <xsl:param name="em.size" select="6.02250006023"/>
    <!-- As browsers and Word: a css pixel is 1/96 inch -->
    <xsl:param name="pixels.per.inch" select="96"/>
    <!-- Only used to describe the value in an error message, e.g. 'width' -->
    <xsl:param name="property" select="''"/>
    <xsl:variable name="emus.per.inch" select="914400"/>

    <xsl:variable name="magnitude">
      <xsl:call-template name="length-magnitude">
        <xsl:with-param name="length" select="$length"/>
      </xsl:call-template>
    </xsl:variable>

    <xsl:variable name="units">
      <xsl:value-of select="substring($length, string-length($magnitude)+1)"/>
    </xsl:variable>

    <xsl:variable name="inches">
      <xsl:choose>
        <xsl:when test="$units = 'px'">
          <xsl:value-of select="$magnitude div $pixels.per.inch"/>
        </xsl:when>
        <xsl:when test="$units = 'em'">
          <xsl:value-of select="$magnitude div $em.size"/>
        </xsl:when>
        <xsl:when test="$units = 'cm'">
          <xsl:value-of select="$magnitude div 2.54"/>
        </xsl:when>
        <xsl:when test="$units = 'mm'">
          <xsl:value-of select="$magnitude div 25.4"/>
        </xsl:when>
        <xsl:when test="$units = 'in'">
          <xsl:value-of select="$magnitude"/>
        </xsl:when>
        <xsl:when test="$units = 'pt'">
          <xsl:value-of select="$magnitude div 72"/>
        </xsl:when>
        <xsl:otherwise>
          <xsl:message>
            <xsl:text>Unrecognized unit of measure: '</xsl:text>
            <xsl:value-of select="$units"/>
            <xsl:text>' in </xsl:text>
            <xsl:if test="string-length($property) > 0">
              <xsl:value-of select="$property"/>
              <xsl:text> </xsl:text>
            </xsl:if>
            <xsl:text>'</xsl:text>
            <xsl:value-of select="$length"/>
            <xsl:text>' (expected px, em, cm, mm, in or pt)</xsl:text>
            <xsl:call-template name="describe-context"/>
          </xsl:message>
        </xsl:otherwise>
      </xsl:choose>
    </xsl:variable>

    <!-- EMUs are whole numbers (ST_PositiveCoordinate); a fraction makes Word reject the file -->
    <xsl:value-of select="round($inches * $emus.per.inch)"/>
  </xsl:template>

  <!-- template as function used to get the width or height of an image in points. -->
  <xsl:template name="image-dimension">
    <xsl:param name="style" />
    <xsl:param name="data-value" />
    <xsl:param name="type" />

    <xsl:variable name="size">
      <xsl:choose>
        <xsl:when test="string-length($data-value) > 0">
          <xsl:value-of select="$data-value" />
        </xsl:when>
        <xsl:when test="contains($style, concat($type,':'))">
          <xsl:value-of select="translate(str:tokenize(substring-after($style, concat($type,':')), ';')[1],'&#x20;&#x9;&#xD;&#xA;','')" />
        </xsl:when>
        <xsl:otherwise>1</xsl:otherwise>
      </xsl:choose>
    </xsl:variable>
    <xsl:call-template name="length-in-emus">
      <xsl:with-param name="length" select="$size"/>
      <xsl:with-param name="property" select="$type"/>
    </xsl:call-template>
  </xsl:template>

  <!--
    Describes the context node for error messages: the element as a tag with its attributes
    (long values shortened, e.g. data: urls) and a little of the text before and after it.
  -->
  <xsl:template name="describe-context">
    <xsl:param name="node" select="."/>
    <xsl:param name="max" select="60"/>
    <xsl:for-each select="$node[self::*]">
      <xsl:text>&#xA;  element: &lt;</xsl:text>
      <xsl:value-of select="name()"/>
      <xsl:for-each select="@*">
        <xsl:text> </xsl:text>
        <xsl:value-of select="name()"/>
        <xsl:text>="</xsl:text>
        <xsl:value-of select="substring(., 1, $max)"/>
        <xsl:if test="string-length(.) > $max">...</xsl:if>
        <xsl:text>"</xsl:text>
      </xsl:for-each>
      <xsl:text>&gt;</xsl:text>
    </xsl:for-each>
    <xsl:variable name="before">
      <xsl:for-each select="$node/preceding::text()[position() &lt;= 10]">
        <xsl:value-of select="."/>
        <xsl:text> </xsl:text>
      </xsl:for-each>
    </xsl:variable>
    <xsl:variable name="after">
      <xsl:for-each select="$node/following::text()[position() &lt;= 10]">
        <xsl:value-of select="."/>
        <xsl:text> </xsl:text>
      </xsl:for-each>
    </xsl:variable>
    <xsl:variable name="before-text" select="normalize-space($before)"/>
    <xsl:variable name="after-text" select="normalize-space($after)"/>
    <xsl:text>&#xA;  near: "</xsl:text>
    <xsl:if test="string-length($before-text) > $max">...</xsl:if>
    <xsl:value-of select="substring($before-text, string-length($before-text) - $max + 1)"/>
    <xsl:text> [HERE] </xsl:text>
    <xsl:value-of select="substring($after-text, 1, $max)"/>
    <xsl:if test="string-length($after-text) > $max">...</xsl:if>
    <xsl:text>"</xsl:text>
  </xsl:template>
</xsl:stylesheet>
