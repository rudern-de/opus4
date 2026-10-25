<?xml version="1.0" encoding="utf-8"?>
<!--
/**
 * This file is part of OPUS. The software OPUS has been originally developed
 * at the University of Stuttgart with funding from the German Research Net,
 * the Federal Department of Higher Education and Research and the Ministry
 * of Science, Research and the Arts of the State of Baden-Wuerttemberg.
 *
 * OPUS 4 is a complete rewrite of the original OPUS software and was developed
 * by the Stuttgart University Library, the Library Service Center
 * Baden-Wuerttemberg, the North Rhine-Westphalian Library Service Center,
 * the Cooperative Library Network Berlin-Brandenburg, the Saarland University
 * and State Library, the Saxon State Library - Dresden State and University
 * Library, the Bielefeld University Library and the University Library of
 * Hamburg University of Technology with funding from the German Research
 * Foundation and the European Regional Development Fund.
 *
 * LICENCE
 * OPUS is free software; you can redistribute it and/or modify it under the
 * terms of the GNU General Public License as published by the Free Software
 * Foundation; either version 2 of the Licence, or any later version.
 * OPUS is distributed in the hope that it will be useful, but WITHOUT ANY
 * WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
 * FOR A PARTICULAR PURPOSE. See the GNU General Public License for more
 * details. You should have received a copy of the GNU General Public License
 * along with OPUS; if not, write to the Free Software Foundation, Inc., 51
 * Franklin Street, Fifth Floor, Boston, MA 02110-1301, USA.
 *
 * @copyright   Copyright (c) 2009, OPUS 4 development team
 * @license     http://www.gnu.org/licenses/gpl.html General Public License
 */
-->

<xsl:stylesheet version="1.0"
                xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:php="http://php.net/xsl"
                exclude-result-prefixes="php">

   <xsl:include href="templates/services.xslt"/>
   <xsl:include href="templates/metadata.xslt"/>
   <xsl:include href="templates/functions.xslt"/>
   <xsl:include href="templates/main.xslt"/>

    <xsl:output method="xml" omit-xml-declaration="yes" />

    <xsl:param name="baseUrlServer" />
    <xsl:param name="baseUrl" />
    <xsl:param name="layoutPath" />
    <xsl:param name="isMailPossible" />
    <xsl:param name="numOfShortAbstractChars" />
    <xsl:param name="docLang" select="//Opus_Document/@Language" />
    <xsl:param name="urnResolverUrl" />

    <xsl:key name="list" match="/Opus/Opus_Document/Subject[@Type='uncontrolled']" use="@Language"/>
    <xsl:key name="userCollections-by-roleId" match="Collection[@RoleName!='institutes' and @RoleName!='projects' and @RoleName!='ccs' and @RoleName!='ddc' and @RoleName!='msc' and @RoleName!='pacs' and @RoleName!='bk' and @RoleName!='jel']" use="@RoleId"/>

    <xsl:template match="/">
        <div about="{/Opus/Opus_Document/TitleMain/@Value}">
            <xsl:apply-templates select="Opus/Opus_Document" />
        </div>
    </xsl:template>

    <!-- Suppress spilling values with no corresponding templates -->
    <xsl:template match="@*|node()" />

    <!-- here you can change the order of the fields, just change the order of the apply-templates-rows
    if there is a choose-block for the field, you have to move the whole choose-block
    if you wish new fields, you have to add a new line xsl:apply-templates...
    and a special template for each new field below, too -->
    <xsl:template match="Opus_Document">

      <!-- main data templates defined in templates/main.xsl -->
       <div id="titlemain-wrapper">
         <xsl:call-template name="Title" />
      </div>

      <div id="result-data">
         <div id ="author">
            <xsl:call-template name="Author" />
         </div>

         <xsl:if test="TitleAbstract">
         <div id="abstract">
            <xsl:call-template name="SortedAbstracts" />
         </div>
         </xsl:if>
      </div>

      <!-- service templates defined in templates/services.xsl -->
      <div id="services" class="services-menu">
         <xsl:if test="normalize-space(File/@PathName) and File[@VisibleInFrontdoor='1']">
             <xsl:choose>
                <xsl:when test="php:functionString('Application_Xslt::embargoHasPassed', @Id)">
                    <div id="download-fulltext" class="services">
                       <h3>
                          <xsl:call-template name="translateString">
                             <xsl:with-param name="string">frontdoor_download_options</xsl:with-param>
                          </xsl:call-template>
                       </h3>
                       <ul>
                           <xsl:choose>
                               <xsl:when test="php:functionString('Application_Xslt::customFileSortingEnabled', @Id)">
                                  <xsl:apply-templates select="File[@VisibleInFrontdoor='1']">
                                     <xsl:sort select="@SortOrder" data-type="number" />
                                  </xsl:apply-templates>
                               </xsl:when>
                               <xsl:otherwise>
                                   <xsl:apply-templates select="File[@VisibleInFrontdoor='1']">
                                     <xsl:sort select="@Label"/>
                                  </xsl:apply-templates>
                               </xsl:otherwise>
                           </xsl:choose>
                       </ul>
                    </div>
                </xsl:when>
                <xsl:otherwise>
                     <xsl:apply-templates select="EmbargoDate" mode="fileDownloadEmbargo"/>
                </xsl:otherwise>

            </xsl:choose>
            <!-- PDF inline viewer -->
            <!-- snip -->
            <div id="flipbook-view-background">&#160;</div>
            <div id="flipbook-view-wrapper">
                <div id="flipbook-view-close">
                    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 384 512"><!--! Font Awesome Pro 6.4.0 by @fontawesome - https://fontawesome.com License - https://fontawesome.com/license (Commercial License) Copyright 2023 Fonticons, Inc. --><path d="M342.6 150.6c12.5-12.5 12.5-32.8 0-45.3s-32.8-12.5-45.3 0L192 210.7 86.6 105.4c-12.5-12.5-32.8-12.5-45.3 0s-12.5 32.8 0 45.3L146.7 256 41.4 361.4c-12.5 12.5-12.5 32.8 0 45.3s32.8 12.5 45.3 0L192 301.3 297.4 406.6c12.5 12.5 32.8 12.5 45.3 0s12.5-32.8 0-45.3L237.3 256 342.6 150.6z"/></svg>
                </div>
                <div id="flipbook-view-container">
                    <div id="flipbook-app">&#160;</div>
                    <div id="flipbook-view-nav-prev-page">&#160;</div>
                    <div id="flipbook-view-nav-next-page">&#160;</div>
                </div>
                <div id="flipbook-view-toolbar">
                    <div class="flipbook-view-button-wrapper">
                        <div id="flipbook-view-toolbar-first-page" class="flipbook-button" title="Erste Seite">
                            <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 320 512"><!--! Font Awesome Pro 6.4.0 by @fontawesome - https://fontawesome.com License - https://fontawesome.com/license (Commercial License) Copyright 2023 Fonticons, Inc. --><path d="M267.5 440.6c9.5 7.9 22.8 9.7 34.1 4.4s18.4-16.6 18.4-29V96c0-12.4-7.2-23.7-18.4-29s-24.5-3.6-34.1 4.4l-192 160L64 241V96c0-17.7-14.3-32-32-32S0 78.3 0 96V416c0 17.7 14.3 32 32 32s32-14.3 32-32V271l11.5 9.6 192 160z"/></svg>
                        </div>
                        <div id="flipbook-view-toolbar-prev-page" class="flipbook-button" title="Vorherige Seite">
                            <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 384 512"><!--! Font Awesome Pro 6.4.0 by @fontawesome - https://fontawesome.com License - https://fontawesome.com/license (Commercial License) Copyright 2023 Fonticons, Inc. --><path d="M73 39c-14.8-9.1-33.4-9.4-48.5-.9S0 62.6 0 80V432c0 17.4 9.4 33.4 24.5 41.9s33.7 8.1 48.5-.9L361 297c14.3-8.7 23-24.2 23-41s-8.7-32.2-23-41L73 39z" transform="rotate(180, 192, 256)"/></svg>
                        </div>

                        <div class="page-info">Seite <span id="flipbook-view-toolbar-current-page">:</span>/<span id="flipbook-view-toolbar-last-page-number">:</span></div>

                        <div id="flipbook-view-toolbar-next-page" class="flipbook-button" title="Nächste Seite">
                            <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 384 512"><!--! Font Awesome Pro 6.4.0 by @fontawesome - https://fontawesome.com License - https://fontawesome.com/license (Commercial License) Copyright 2023 Fonticons, Inc. --><path d="M73 39c-14.8-9.1-33.4-9.4-48.5-.9S0 62.6 0 80V432c0 17.4 9.4 33.4 24.5 41.9s33.7 8.1 48.5-.9L361 297c14.3-8.7 23-24.2 23-41s-8.7-32.2-23-41L73 39z"/></svg>
                        </div>
                        <div id="flipbook-view-toolbar-last-page" class="flipbook-button" title="Letzte Seite">
                            <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 320 512"><!--! Font Awesome Pro 6.4.0 by @fontawesome - https://fontawesome.com License - https://fontawesome.com/license (Commercial License) Copyright 2023 Fonticons, Inc. --><path d="M52.5 440.6c-9.5 7.9-22.8 9.7-34.1 4.4S0 428.4 0 416V96C0 83.6 7.2 72.3 18.4 67s24.5-3.6 34.1 4.4l192 160L256 241V96c0-17.7 14.3-32 32-32s32 14.3 32 32V416c0 17.7-14.3 32-32 32s-32-14.3-32-32V271l-11.5 9.6-192 160z"/></svg>
                        </div>
                        <div id="flipbook-view-toolbar-zoom" class="flipbook-button" title="Zoom">
                            <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512"><!--! Font Awesome Pro 6.4.0 by @fontawesome - https://fontawesome.com License - https://fontawesome.com/license (Commercial License) Copyright 2023 Fonticons, Inc. --><path d="M416 208c0 45.9-14.9 88.3-40 122.7L502.6 457.4c12.5 12.5 12.5 32.8 0 45.3s-32.8 12.5-45.3 0L330.7 376c-34.4 25.2-76.8 40-122.7 40C93.1 416 0 322.9 0 208S93.1 0 208 0S416 93.1 416 208zM184 296c0 13.3 10.7 24 24 24s24-10.7 24-24V232h64c13.3 0 24-10.7 24-24s-10.7-24-24-24H232V120c0-13.3-10.7-24-24-24s-24 10.7-24 24v64H120c-13.3 0-24 10.7-24 24s10.7 24 24 24h64v64z"/></svg>
                        </div>
                        <div id="flipbook-view-toolbar-download" class="flipbook-button" title="Download PDF">
                            <a href="">
                                <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512"><!--! Font Awesome Pro 6.4.0 by @fontawesome - https://fontawesome.com License - https://fontawesome.com/license (Commercial License) Copyright 2023 Fonticons, Inc. --><path d="M288 32c0-17.7-14.3-32-32-32s-32 14.3-32 32V274.7l-73.4-73.4c-12.5-12.5-32.8-12.5-45.3 0s-12.5 32.8 0 45.3l128 128c12.5 12.5 32.8 12.5 45.3 0l128-128c12.5-12.5 12.5-32.8 0-45.3s-32.8-12.5-45.3 0L288 274.7V32zM64 352c-35.3 0-64 28.7-64 64v32c0 35.3 28.7 64 64 64H448c35.3 0 64-28.7 64-64V416c0-35.3-28.7-64-64-64H346.5l-45.3 45.3c-25 25-65.5 25-90.5 0L165.5 352H64zm368 56a24 24 0 1 1 0 48 24 24 0 1 1 0-48z"/></svg>
                            </a>
                        </div>
                        <div id="flipbook-view-toolbar-close" class="flipbook-button" title="Schließen">
                            <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 384 512"><!--! Font Awesome Pro 6.4.0 by @fontawesome - https://fontawesome.com License - https://fontawesome.com/license (Commercial License) Copyright 2023 Fonticons, Inc. --><path d="M342.6 150.6c12.5-12.5 12.5-32.8 0-45.3s-32.8-12.5-45.3 0L192 210.7 86.6 105.4c-12.5-12.5-32.8-12.5-45.3 0s-12.5 32.8 0 45.3L146.7 256 41.4 361.4c-12.5 12.5-12.5 32.8 0 45.3s32.8 12.5 45.3 0L192 301.3 297.4 406.6c12.5 12.5 32.8 12.5 45.3 0s12.5-32.8 0-45.3L237.3 256 342.6 150.6z"/></svg>
                        </div>
                    </div>
                </div>
            </div>
            <script type="module" src="/assets/flipbook/opus.js">
                <xsl:text>//</xsl:text>
            </script>
  <!-- snip -->


<!--
            <div id="pdf-view-background">&#160;</div>
            <div id="pdf-view-wrapper">
                <div id="pdf-view-close">
                    <svg xmlns="http://www.w3.org/2000/svg" width="100%" height="100%" viewbox="0 0 150 150" preserveAspectRatio="xMaxYMax meet">
                        <path stroke="#dddddd" stroke-width="20" d="M75,0 L75,150Z M0,75 L150,75z" transform="rotate(45, 75, 75)"/>
                    </svg>
                </div>
                <div id="pdf-view-container">
                    <div id="app"><div class="loader">&#160;</div></div>
                    <div id="pdf-view-nav-prev-page">&#160;</div>
                    <div id="pdf-view-nav-next-page">&#160;</div>
                </div>
            </div>
            <script type="module" src="/assets/flipbook/opus.js">
                <xsl:text>//</xsl:text>
            </script>
-->
            <!-- PDF inline viewer -->
         </xsl:if>

          <div id="export" class="services">
              <xsl:variable name="exportLinks">
                  <xsl:value-of disable-output-escaping="yes" select="php:function('Application_Xslt::exportLinks', 'docId', 'frontdoor')" />
              </xsl:variable>
              <xsl:if test="$exportLinks != ''">
            <h3>
                   <xsl:call-template name="translateString">
                       <xsl:with-param name="string">frontdoor_export_options</xsl:with-param>
                   </xsl:call-template>
            </h3>

                   <xsl:value-of disable-output-escaping="yes" select="$exportLinks" />
              </xsl:if>
         </div>

         <xsl:if test="$printOnDemandEnabled and Licence[@PodAllowed='1']">
            <div id="print-on-demand" class="services">
               <h3>
                  <xsl:call-template name="translateString">
                     <xsl:with-param name="string">frontdoor_pod_options</xsl:with-param>
                  </xsl:call-template>
               </h3>
               <ul>
                  <xsl:call-template name="PrintOnDemand" />
               </ul>
            </div>
         </xsl:if>

         <div id="additional-services" class="services">
            <h3>
               <xsl:call-template name="translateString">
                  <xsl:with-param name="string">frontdoor_additional_options</xsl:with-param>
               </xsl:call-template>
            </h3>
            <div>
               <xsl:call-template name="AdditionalServices"/>
               <xsl:call-template name="MailToAuthor"/>
            </div>
         </div>

      </div>

      <!-- metadata templates defined in templates/metadata.xsl -->
   <table class="result-data frontdoordata">
            <caption>
                <xsl:call-template name="translateString">
                    <xsl:with-param name="string">metadata</xsl:with-param>
                </xsl:call-template>
            </caption>
            <colgroup class="angaben">
                <col class="name"/>
            </colgroup>

            <xsl:apply-templates select="PersonAuthor" />
            <xsl:apply-templates select="Identifier[@Type = 'urn']" />
            <xsl:apply-templates select="Identifier[@Type = 'url']" />
            <xsl:apply-templates select="Identifier[@Type = 'handle']" />
            <xsl:apply-templates select="Identifier[@Type = 'doi']" />
            <xsl:apply-templates select="Identifier[@Type = 'ismn']" />
            <xsl:apply-templates select="Identifier[@Type = 'isbn']" />
            <xsl:apply-templates select="Identifier[@Type = 'issn']" />
            <xsl:apply-templates select="Identifier[@Type = 'arxiv']" />
            <xsl:apply-templates select="Identifier[@Type = 'pmid']" />
            <xsl:apply-templates select="Identifier[@Type = 'union-cat']" />
            <xsl:apply-templates select="TitleParent" mode="mainLanguage" />
            <xsl:apply-templates select="TitleParent" mode="otherLanguage" />
            <xsl:apply-templates select="TitleSub" mode="mainLanguage" />
            <xsl:apply-templates select="TitleSub" mode="otherLanguage" />
            <xsl:apply-templates select="TitleAdditional" mode="mainLanguage" />
            <xsl:apply-templates select="TitleAdditional" mode="otherLanguage" />
            <xsl:apply-templates select="Series[@Visible=1]" >
                <xsl:sort select="@SortOrder" data-type="number" />
            </xsl:apply-templates>
            <xsl:apply-templates select="@PublisherName" />
            <xsl:apply-templates select="@PublisherPlace" />
            <xsl:apply-templates select="PersonEditor" />
            <xsl:apply-templates select="PersonTranslator" />
            <xsl:apply-templates select="PersonContributor" />
            <xsl:apply-templates select="PersonOther" />
            <xsl:apply-templates select="PersonReferee" />
            <xsl:apply-templates select="PersonAdvisor" />
            <xsl:apply-templates select="@Type" />
            <xsl:apply-templates select="@Language" />

            <xsl:choose>
                <xsl:when test="string-length(normalize-space(CompletedDate/@Year)) > 0">
                    <xsl:apply-templates select="CompletedDate" />
                </xsl:when>
                <xsl:when test="normalize-space(@CompletedYear) != '0000'">
                    <xsl:apply-templates select="@CompletedYear" />
                </xsl:when>
            </xsl:choose>
            <xsl:choose>
                <xsl:when test="string-length(normalize-space(PublishedDate/@Year)) > 0">
                    <xsl:apply-templates select="PublishedDate" />
                </xsl:when>
                <xsl:when test="normalize-space(@PublishedYear) != '0000'">
                    <xsl:apply-templates select="@PublishedYear" />
                </xsl:when>
            </xsl:choose>
            <xsl:choose>
                <xsl:when test="string-length(normalize-space(EmbargoDate/@Year)) > 0">
                    <xsl:apply-templates select="EmbargoDate" mode="metadataEmbargo" />
                </xsl:when>
            </xsl:choose>

            <xsl:apply-templates select="ThesisPublisher" />
            <xsl:apply-templates select="ThesisGrantor" />
            <xsl:apply-templates select="ThesisDateAccepted" />
            <xsl:apply-templates select="@CreatingCorporation" />
            <xsl:apply-templates select="@ContributingCorporation" />
            
            <!-- Conferences -->
            <xsl:variable name="numOfConferences" select="count(Enrichment[@KeyName='OpusConferenceName'])" />
            <xsl:if test="$numOfConferences &gt; 0">
                <xsl:call-template name="conferences">
                    <xsl:with-param name="counter" select="1" />
                    <xsl:with-param name="numOfConferences" select="$numOfConferences" />
                </xsl:call-template>
            </xsl:if>
            
            <xsl:apply-templates select="ServerDatePublished" />

            <!-- Subjects section:  New subjects must be introduced right here. -->
            <!-- we need to apply a hack (so called Muenchian grouping) here since XSLT's 2.0 for-each-group feature is currently not supported -->
            <xsl:if test="Subject[@Type='uncontrolled']">
                <tr>
                    <th class="name">
                        <xsl:call-template name="translateString">
                            <xsl:with-param name="string">subject_frontdoor_uncontrolled</xsl:with-param>
                        </xsl:call-template>
                        <xsl:text>:</xsl:text>
                    </th>

                    <td>
                        <em class="data-marker subject">
                            <xsl:for-each select="Subject[@Type='uncontrolled'][generate-id(.)=generate-id(key('list', @Language))]/@Language">
                                <xsl:sort/>
                                <xsl:for-each select="key('list', .)">
                                    <xsl:sort select="@Value" />
                                    <xsl:value-of select="@Value"/>
                                    <xsl:if test="position() != last()">; </xsl:if>
                                </xsl:for-each>
                                <xsl:if test="position() != last()">
                                    <br/>
                                </xsl:if>
                            </xsl:for-each>
                        </em>
                    </td>
                </tr>
            </xsl:if>
            <xsl:choose>
                <xsl:when test="php:functionString('Application_Xslt::optionEnabled', 'frontdoor.subjects.alphabeticalSorting')">
                    <xsl:apply-templates select="Subject[@Type='swd']">
                        <xsl:sort select="@Value"/>
                    </xsl:apply-templates>
                </xsl:when>
                <xsl:otherwise>
                    <xsl:apply-templates select="Subject[@Type='swd']" />
                </xsl:otherwise>
            </xsl:choose>
           <xsl:apply-templates select="Subject[@Type='psyndex']">
                <xsl:sort select="@Value"/>
            </xsl:apply-templates>
            <!-- End Subjects -->

            <xsl:apply-templates select="@Volume" />
            <xsl:apply-templates select="@Issue" />
            <xsl:apply-templates select="@ArticleNumber" />
            <xsl:apply-templates select="@Edition" />
            <xsl:apply-templates select="@PageNumber" />
            <xsl:apply-templates select="@PageFirst" />
            <xsl:apply-templates select="@PageLast" />
            <xsl:apply-templates select="@PublicationState" />
            <xsl:apply-templates select="Note[@Visibility='public']" />
            
            <!-- Enrichment Section: add the enrichment keys that have to be displayed in frontdoor -->
            <xsl:apply-templates select="Enrichment[@KeyName='Event']" />
            <xsl:apply-templates select="Enrichment[@KeyName='Relation']" />
            <xsl:apply-templates select="Enrichment[@KeyName='City']" />
            <xsl:apply-templates select="Enrichment[@KeyName='Country']" />
            <!-- Enrichment Fields for Opus3 Documents -->
            <xsl:apply-templates select="Enrichment[@KeyName='SourceTitle']" />
            <xsl:apply-templates select="Enrichment[@KeyName='SourceSwb']" />
            <xsl:apply-templates select="Enrichment[@KeyName='ClassRvk']" />
            <xsl:apply-templates select="Enrichment[@KeyName='ContributorsName']" />
            <xsl:apply-templates select="Enrichment[@KeyName='NeuesSelect']" />
            <!-- End Enrichtments -->

            <!-- Collection Roles Section: add the collection roles keys that have to be displayed in frontdoor -->
            <xsl:apply-templates select="Collection[@RoleName='institutes']">
                <xsl:sort select="@DisplayFrontdoor" />
            </xsl:apply-templates>
            <xsl:apply-templates select="Collection[@RoleName='projects']" />

            <xsl:apply-templates select="Collection[@RoleName='ccs']" />
            <xsl:apply-templates select="Collection[@RoleName='ddc']" />
            <xsl:apply-templates select="Collection[@RoleName='msc']" >
                <xsl:sort select="@Number"/>
            </xsl:apply-templates>
            <xsl:apply-templates select="Collection[@RoleName='pacs']" />
            <xsl:apply-templates select="Collection[@RoleName='bk']" />
            <xsl:apply-templates select="Collection[@RoleName='jel']" />
            <xsl:apply-templates select="Identifier[@Type = 'serial']" />

            <xsl:for-each select="Collection[@RoleName!='institutes' and @RoleName!='projects' and @RoleName!='ccs' and @RoleName!='ddc' and @RoleName!='msc' and @RoleName!='pacs' and @RoleName!='bk' and @RoleName!='jel'][count(. | key('userCollections-by-roleId', @RoleId)[1]) = 1]">
                <xsl:apply-templates select="key('userCollections-by-roleId', @RoleId)" />
            </xsl:for-each>
            <!-- End Collection Roles -->

            <xsl:apply-templates select="Patent" />
            <xsl:apply-templates select="Licence" />

            <xsl:if test="php:functionString('Application_Xslt::isDisplayField', 'BelongsToBibliography')">
                <xsl:apply-templates select="@BelongsToBibliography" />
            </xsl:if>
        </table>

    </xsl:template>

</xsl:stylesheet>
