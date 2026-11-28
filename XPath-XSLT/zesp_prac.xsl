<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform" version="1.0">

  <xsl:template match="/">
    <html>
      <head>
        <meta charset="UTF-8"/>
        <style>
          body { font-family: Arial, sans-serif; margin: 20px; }
          h1 { color: #333; }
          h2 { color: #555; border-bottom: 1px solid #ccc; padding-bottom: 4px; }
          ol { margin-bottom: 24px; }
          table { border-collapse: collapse; width: 60%; margin-bottom: 8px; }
          th, td { border: 1px solid #ccc; padding: 6px 10px; text-align: left; }
          th { background: #f0f0f0; }
          .count { font-style: italic; color: #666; margin-bottom: 20px; } 
        </style>
        <title>Zespoły</title>
      </head>
      <body>
        <h1>ZESPOŁY:</h1>

        <ol>
          <xsl:apply-templates select="ZESPOLY/ROW" mode="lista"/>
        </ol>

        <xsl:apply-templates select="ZESPOLY/ROW" mode="szczegoly"/>
      </body>
    </html>
  </xsl:template>

  <xsl:template match="ROW" mode="lista">
    <li>
      <a href="#{ID_ZESP}"><xsl:value-of select="NAZWA"/></a>
    </li>
  </xsl:template>

  <xsl:template match="ROW" mode="szczegoly">
    <h2 id="{ID_ZESP}"><xsl:value-of select="NAZWA"/></h2>
    <p>Adres: <xsl:value-of select="ADRES"/></p>

    <xsl:variable name="liczba" select="count(PRACOWNICY/ROW)"/>

    <xsl:if test="$liczba &gt; 0">
      <table>
        <tr>
          <th>Nazwisko</th>
          <th>Etat</th>
          <th>Zatrudniony</th>
          <th>Płaca pod.</th>
          <th>Płaca dod.</th>
          <th>Szef</th>
        </tr>
        <xsl:apply-templates select="PRACOWNICY/ROW">
          <xsl:sort select="NAZWISKO"/>
        </xsl:apply-templates>
      </table>
    </xsl:if>

    <p class="count">Liczba pracowników: <xsl:value-of select="$liczba"/></p>
  </xsl:template>

  <xsl:template match="PRACOWNICY/ROW">
    <xsl:variable name="id_szefa" select="ID_SZEFA"/>
    <xsl:variable name="nazwisko_szefa"
      select="//PRACOWNICY/ROW[ID_PRAC = $id_szefa]/NAZWISKO"/>

    <tr>
      <td><xsl:value-of select="NAZWISKO"/></td>
      <td><xsl:value-of select="ETAT"/></td>
      <td><xsl:value-of select="ZATRUDNIONY"/></td>
      <td><xsl:value-of select="PLACA_POD"/></td>
      <td><xsl:value-of select="PLACA_DOD"/></td>
      <td>
        <xsl:choose>
          <xsl:when test="$nazwisko_szefa != ''">
            <xsl:value-of select="$nazwisko_szefa"/>
          </xsl:when>
          <xsl:otherwise>brak</xsl:otherwise>
        </xsl:choose>
      </td>
    </tr>
  </xsl:template>

</xsl:stylesheet>
