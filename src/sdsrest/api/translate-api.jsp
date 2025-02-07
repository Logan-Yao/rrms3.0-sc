<%@ include file="/sdsrest/inc/std_header.jspf" %>
<%@ include file="/sdsrest/inc/jdbx.jspf" %>
<%@ include file="/sdsrest/inc/json.jspf" %>

<c:if test="${(empty whoami) or (whoami.JSESSIONIDSSO ne cookie.JSESSIONIDSSO.value)}"> <c:import url="/whoami.jsp" var="whoami_out" /> </c:if>

<%
    Map<String, Object> sqlParam = new LinkedHashMap <>();
    pageContext.setAttribute( "sqlParam", sqlParam );
    Jdbx jdbx = new Jdbx(pageContext); 
%>

<c:set var="sql">
    SELECT cached_result 
      FROM translate_cache
     WHERE  source_hash = sha2(:source_text,256)
       AND  target_lang = :target_lang
       AND  source_text = :source_text
</c:set>
<c:set target="${sqlParam}" property="target_lang"    value="${param.tarlang}" />
<c:set target="${sqlParam}" property="source_text"    value="${param.text}" />

<%
    String text = request.getParameter("text");
    if ( text==null || text.isEmpty() ) {
        throw new IllegalArgumentException( "text is empty");
    }

    String srclang = request.getParameter("srclang");

    String tarlang = request.getParameter("tarlang");
    if ( tarlang==null || tarlang.isEmpty() ) {
        throw new IllegalArgumentException( "tarlang is empty");
    }

    jdbx.executeQuery( "${sql}",     "${sqlParam}", "rs",     -1 );
%>

<%-- if we can find cached result from database --%>
<c:if test="${rs.rowCount gt 0}">
    <c:out value="${rs.rows[0].cached_result}" escapeXml="false"/>
</c:if>

<c:if test="${rs.rowCount le 0}">
<%
    /*
    优先使用DEEPL，对于DEEPL所支持的源语言-目标语言组合使用DEEPL。 否则使用GOOGLE
    */

    Map<String, String> deeplSource = new TreeMap<>(String.CASE_INSENSITIVE_ORDER);
    pageContext.setAttribute( "deeplSource", deeplSource );

    // curl https://api.deepl.com/v2/languages -d auth_key=XXXXXXXXXXXX -d type=source
    // 20220421现在，支持下列语言
    deeplSource.put("vi",   "Vietnamese" );
    deeplSource.put("BG",   "Bulgarian" );
    deeplSource.put("CS",   "Czech" );
    deeplSource.put("DA",   "Danish" );
    deeplSource.put("DE",   "German" );
    deeplSource.put("EL",   "Greek" );
    deeplSource.put("EN",   "English" );
    deeplSource.put("ES",   "Spanish" );
    deeplSource.put("ET",   "Estonian" );
    deeplSource.put("FI",   "Finnish" );
    deeplSource.put("FR",   "French" );
    deeplSource.put("HU",   "Hungarian" );
    deeplSource.put("IT",   "Italian" );
    deeplSource.put("JA",   "Japanese" );
    deeplSource.put("LT",   "Lithuanian" );
    deeplSource.put("LV",   "Latvian" );
    deeplSource.put("NL",   "Dutch" );
    deeplSource.put("PL",   "Polish" );
    deeplSource.put("PT",   "Portuguese" );
    deeplSource.put("RO",   "Romanian" );
    deeplSource.put("RU",   "Russian" );
    deeplSource.put("SK",   "Slovak" );
    deeplSource.put("SL",   "Slovenian" );
    deeplSource.put("SV",   "Swedish" );
    deeplSource.put("ZH",   "Chinese" );
    deeplSource.put("ZH-CN","Chinese (simplified)" );


    Map<String, String> deeplTarget = new TreeMap<>(String.CASE_INSENSITIVE_ORDER);
    pageContext.setAttribute( "deeplTarget", deeplTarget );

    // curl https://api.deepl.com/v2/languages -d auth_key=XXXXXXXXXXXX -d type=target
    // 20220421现在，支持下列语言
    deeplTarget.put("BG", 	"Bulgarian");
    deeplTarget.put("CS", 	"Czech");
    deeplTarget.put("DA", 	"Danish" );
    deeplTarget.put("DE", 	"German" );
    deeplTarget.put("EL", 	"Greek" );
    deeplTarget.put("EN", 	"English" );
    deeplTarget.put("EN-GB","English (British)" );
    deeplTarget.put("EN-US","English (American)" );
    deeplTarget.put("ES", 	"Spanish" );
    deeplTarget.put("ET", 	"Estonian" );
    deeplTarget.put("FI", 	"Finnish" );
    deeplTarget.put("FR", 	"French" );
    deeplTarget.put("HU", 	"Hungarian" );
    deeplTarget.put("IT", 	"Italian" );
    deeplTarget.put("JA", 	"Japanese" );
    deeplTarget.put("LT", 	"Lithuanian" );
    deeplTarget.put("LV", 	"Latvian" );
    deeplTarget.put("NL", 	"Dutch" );
    deeplTarget.put("PL", 	"Polish" );
    deeplTarget.put("PT", 	"Portuguese" );
    deeplTarget.put("PT-BR","Portuguese (Brazilian)" );
    deeplTarget.put("PT-PT","Portuguese (European)" );
    deeplTarget.put("RO", 	"Romanian" );
    deeplTarget.put("RU", 	"Russian" );
    deeplTarget.put("SK", 	"Slovak" );
    deeplTarget.put("SL", 	"Slovenian" );
    deeplTarget.put("SV", 	"Swedish" );
    deeplTarget.put("ZH", 	"Chinese (simplified)" );
    deeplTarget.put("ZH-CN","Chinese (simplified)" );

    if ( ( srclang==null || srclang.isEmpty() || deeplSource.containsKey(srclang)) &&
         deeplTarget.containsKey(tarlang)  ){
        pageContext.setAttribute( "provider", "deepl");
    }
%>

<c:if test="${empty provider}">
    <c:set var="provider" value="google" />
</c:if>

<c:url var="forwardURL"  value="translate-${provider}.jsp">
</c:url>

<c:import url="${forwardURL}" charEncoding="UTF-8" />

</c:if>