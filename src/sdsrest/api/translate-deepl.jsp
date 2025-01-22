<%@ include file="/sdsrest/inc/std_header.jspf" %>
<%@ include file="/sdsrest/inc/jdbx.jspf" %>
<%@ include file="/sdsrest/inc/json.jspf" %>
<%  Json json = new Json(pageContext); %>

<c:set var="auth_key" value="98269d27-3b50-146f-ef4f-956fee855979" />

<c:catch var="e">
    <%
        if ( null != request.getParameter("text") ) {
            String[] textItems = request.getParameter("text").split("<t:br>");
            pageContext.setAttribute( "textItems", textItems );
        }
    %>
    <c:url var="deepl" value="https://api.deepl.com/v2/translate" >
        <c:param name="auth_key"    value="${auth_key}" />
        <c:param name="source_lang" value="${param.srclang}" />
        <c:param name="target_lang" value="${param.tarlang}" />
        <c:forEach var="sentence" items="${textItems}" >
            <c:param name = "text" value = "${sentence}" />
        </c:forEach>
    </c:url>

    <%-- http post for long text --%>
    <%@page import="java.net.URL" %>
    <%@page import="java.net.URLConnection" %>
    <%
        String deepl = (String)pageContext.getAttribute("deepl");
        int    q_loc = deepl.indexOf("?");
        if ( q_loc <0 ) q_loc=deepl.length();
        String url   = deepl.substring(0,q_loc);
        String query = deepl.substring(q_loc+1);

        String charset = "UTF-8";
        
        URLConnection urlConnection = new URL(url).openConnection();
        urlConnection.setUseCaches(false);
        urlConnection.setDoOutput(true); // Triggers POST.
        urlConnection.setRequestProperty("accept-charset", charset);
        urlConnection.setRequestProperty("content-type", "application/x-www-form-urlencoded");
        
        try( OutputStreamWriter writer = new OutputStreamWriter(urlConnection.getOutputStream(), charset) ){
            writer.write(query);
        }
        
        String cached_result="";
        try( InputStream result = urlConnection.getInputStream();
             BufferedReader in  = new BufferedReader(new InputStreamReader(result)) ){
            String line = null;
            while((line = in.readLine()) != null) {
                out.println(line);
                cached_result += line + "\n";
            }
        }
        pageContext.setAttribute( "cached_result", cached_result );
    %>


</c:catch>

<%-- replace auth_key in error message --%>
<c:if test="${not empty e}">
    <c:set var="errorMessage" value="${fn:replace(e.toString(), auth_key, 'your_auth_key')}" />
    <% json.output( "${errorMessage}"); %>
</c:if>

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
           VALUES( :target_lang, sha2(:source_text,256), :source_text, JSON_MERGE(:cached_result, '{"cached_result":true}') )
    </c:set>

    <c:set target="${sqlParam}" property="target_lang"    value="${param.tarlang}" />
    <c:set target="${sqlParam}" property="source_text"    value="${param.text}" />
    <c:set target="${sqlParam}" property="cached_result"  value="${cached_result}" />
    <% jdbx.executeUpdate( "${sql}", "${sqlParam}", "rowCount" );  %>

</c:if>