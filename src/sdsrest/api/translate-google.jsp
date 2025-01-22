<%@ include file="/sdsrest/inc/std_header.jspf" %>
<%@ include file="/sdsrest/inc/jdbx.jspf" %>
<%@ include file="/sdsrest/inc/json.jspf" %>
<%  Json json = new Json(pageContext); %>

<%@page import="com.google.cloud.translate.v3.LocationName" %>
<%@page import="com.google.cloud.translate.v3.TranslateTextRequest" %>
<%@page import="com.google.cloud.translate.v3.TranslateTextResponse" %>
<%@page import="com.google.cloud.translate.v3.Translation" %>
<%@page import="com.google.cloud.translate.v3.TranslationServiceClient" %>

<c:set var="translatedBy" value="Google" />

<%!

  // Project name:   Translator634
  // Project ID:     alien-grove-272300
  // Project number: 876506516161
  final String projectId = "alien-grove-272300";

  // Translating Text
  JSONArray translateText(String[] sourceArray, String sourceLanguage, String targetLanguage )
      throws IOException {

    JSONArray result = new JSONArray();

    // Initialize client that will be used to send requests. This client only needs to be created
    // once, and can be reused for multiple requests. After completing all of your requests, call
    // the "close" method on the client to safely clean up any remaining background resources.
    try (TranslationServiceClient client = TranslationServiceClient.create()) {
      // Supported Locations: `global`, [glossary location], or [model location]
      // Glossaries must be hosted in `us-central1`
      // Custom Models must use the same location as your model. (us-central1)
      LocationName parent = LocationName.of(projectId, "global");

      // Supported Mime Types: https://cloud.google.com/translate/docs/supported-formats
      TranslateTextRequest.Builder builder = 
          TranslateTextRequest.newBuilder()
              .setParent(parent.toString())
              .setMimeType("text/plain")
              .setSourceLanguageCode(sourceLanguage!=null ? sourceLanguage : "")
              .setTargetLanguageCode(targetLanguage);
      for (String text : sourceArray ) {
        builder = builder.addContents(text);
      } 
      TranslateTextRequest request = builder.build();

      // get response from GOOGLE cloud transalte
      TranslateTextResponse response = client.translateText(request);
      
      // collect  the translation for each input text provided
      for (Translation translation : response.getTranslationsList() ) {
        result.put ( new JSONObject().put( "text", translation.getTranslatedText()) );
      }
    }
    
    return result;
  }
%>



<%-- 如有错误，捕获到e中 --%>
<c:catch var="e">
<%
    String srclang = request.getParameter("srclang");

    String text = request.getParameter("text");
    if ( text==null || text.isEmpty() ) {
        throw new IllegalArgumentException( "text is empty");        
    }

    String tarlang = request.getParameter("tarlang");
    if ( tarlang==null || tarlang.isEmpty() ) {
        throw new IllegalArgumentException( "tarlang is empty");        
    }

    pageContext.setAttribute(
        "translations", 
        translateText( text.split("<t:br>"), srclang, tarlang ) 
    );
%>
</c:catch>

<%-- 输出结果 --%>
<c:choose>
     <c:when test="${not empty e}">
        <c:set var="errorMessage" value="${e.toString()}" />
        <%-- 
            Exception e = (Exception)pageContext.getAttribute("e");
            e.printStackTrace(); 
        --%>
        <% json.output( "${errorMessage}", "${translatedBy}" ); %>
    </c:when>
    <c:otherwise>
        <% json.output( "${translations}", "${translatedBy}" ); %>
    </c:otherwise>
</c:choose>

<%-- save the result into database --%>
<c:if test="${empty e}">

    <%
        Map<String, Object> sqlParam = new LinkedHashMap <>();
        pageContext.setAttribute( "sqlParam", sqlParam );
        Jdbx jdbx = new Jdbx(pageContext); 
    %>

    <c:set var="sql">
        REPLACE INTO translate_cache 
                 (  target_lang, source_hash,             source_text,  cached_result )
           VALUES( :target_lang, sha2(:source_text,256), :source_text, '{"translations":${translations}, "cached_result":true, "translatedBy":"${translatedBy}"}' )
    </c:set>

    <c:set target="${sqlParam}" property="target_lang"    value="${param.tarlang}" />
    <c:set target="${sqlParam}" property="source_text"    value="${param.text}" />
    <% jdbx.executeUpdate( "${sql}", "${sqlParam}", "rowCount" );  %>

</c:if>