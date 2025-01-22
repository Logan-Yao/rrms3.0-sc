<%@ include file="/sdsrest/inc/std_header.jspf" %>
<%@ include file="/sdsrest/inc/jdbx.jspf" %>
<%@ include file="/sdsrest/inc/json.jspf" %>
<%@ include file="/sdsrest/inc/misc.jspf" %>
<%@ include file="/sdsrest/inc/stored_sql_xml.jspf" %>
<%@ include file="/sdsrest/inc/log.jspf" %>

<%@ page import="java.util.regex.*" %>

<c:if test="${empty whoami}"> <c:import url="/whoami.jsp" var="whoami_out" /> </c:if>

<%
    Map<String,Map<String,String>> stored_sql = (Map<String,Map<String,String>>)application.getAttribute("global_stored_sql");
    if ( null== stored_sql ){
        stored_sql = new Stored_SQL_XML(pageContext).load();
        application.setAttribute("global_stored_sql", stored_sql );
    }

    Json json = new Json(pageContext);

    Jdbx jdbx = null;
    String SQL_ID = request.getParameter("SQL_ID");
    if (null != SQL_ID && SQL_ID.endsWith("@chat")) {
        jdbx=new Jdbx(pageContext, "chat");
    }else{
        jdbx=new Jdbx(pageContext);
    }
    jdbx.bHoldConn = true;

    Map<String, Object> sqlParam = new LinkedHashMap<>();
    pageContext.setAttribute( "sqlParam", sqlParam );

    pageContext.setAttribute( "userid", request.getRemoteUser() );

    Misc misc = new Misc(pageContext);
%>

<%-- 如有错误，捕获到e中 --%>
<c:catch var="e">
    <%
        if ( null==pageContext.getAttribute("payloadJson", PageContext.REQUEST_SCOPE) ) {
            json.getBodyRawJson("payloadText", "payloadJson" );
        }
        json.toMap("${payloadJson}", "jr" );

        new APILog().start( pageContext, (String)pageContext.getAttribute("payloadText", PageContext.REQUEST_SCOPE) ); 
    %>

    <% misc.assert_EL_Exp("${not empty param.SQL_ID}", "SQL_ID is required." ); %>
    <c:set target="${sqlParam}" property="SQL_ID"    value="${[ param.SQL_ID ]}" />

    <% 
        Map<String,String> rowMap = stored_sql.get(request.getParameter("SQL_ID"));
        misc.assert_Boolean( null!=rowMap, "sql not found in stored_sql.xml");

        pageContext.setAttribute("sql",    rowMap.get("sqlstatement"));
        pageContext.setAttribute("sqlType",rowMap.get("sqltype"));
    %>

    <% misc.assert_EL_Exp("${not empty sql}"   , "sqlStatement is empty" ); %>
    <% misc.assert_EL_Exp("${sqlType eq 'SELECT' or  sqlType eq 'INSERT' or  sqlType eq 'UPDATE' or  sqlType eq 'DELETE' or  sqlType eq 'MERGE'}"   , "invalid sqlType" ); %>


    <% sqlParam.clear(); %>
    <c:forEach var="p" items="${jr}">
        <c:set target="${sqlParam}" property="${p.key}"    value="${[ p.value ]}" />
    </c:forEach>
    <c:set target="${sqlParam}" property="user_id"          value="${whoami.user_id}" />
    <c:set target="${sqlParam}" property="organization_id"  value="${whoami.organization_id}" />

    <%
        String sql = (String)pageContext.getAttribute("sql");
        if ( sql.toLowerCase().contains("sds.rrms_encrypt") ||
             sql.toLowerCase().contains("sds.rrms_decrypt") ){

            String sql_0 = "SET block_encryption_mode=:block_encryption_mode, @rrms_aeskey=unhex(:rrms_aeskey_hex), @rrms_initvector=unhex(:rrms_initvector_hex)";
            pageContext.setAttribute( "sql_0", sql_0 );

            Map<String, Object> sqlParam_0 = new LinkedHashMap<>();
            pageContext.setAttribute( "sqlParam_0", sqlParam_0 );                

            String k, v;
            k = "block_encryption_mode";
            v = (String)application.getInitParameter(k);
            if (null==v || v.isEmpty()){
                throw new RuntimeException( "InitParameter not defined. Parameter Name: " + k );
            }else{
                sqlParam_0.put( k, v );
            }

            k = "rrms_aeskey_hex";
            v = (String)application.getInitParameter(k);
            if (null==v || v.isEmpty()){
                throw new RuntimeException( "InitParameter not defined. Parameter Name: " + k );
            }else{
                sqlParam_0.put( k, v );
            }

            k = "rrms_initvector_hex";
            v = (String)application.getInitParameter(k);
            if (null==v || v.isEmpty()){
                throw new RuntimeException( "InitParameter not defined. Parameter Name: " + k );
            }else{
                sqlParam_0.put( k, v );
            }
        }
    %>
    <c:if test="${not empty sql_0}">
        <%  jdbx.executeUpdate( "${sql_0}", "${sqlParam_0}", "rowCount" ); %>
    </c:if>

    <%-- convert DC_d4 to DC_d4_d2 --%>
    <c:if test="${fn:contains(sql, '@DC_d4@') and (not empty sqlParam.DC_d4)}">
        <c:set var="sql2">
            SELECT  MAX(id) as DC_d4_d2 FROM HCTRegulationList WHERE id LIKE concat(:DC_d4,'%')
        </c:set>
        <% jdbx.executeQuery( "${sql2}",     "${sqlParam}", "rs2",     -1 );  %>
        <c:set var="DC_d4_d2"   value="${rs2.rows[0]['DC_d4_d2']}" />

        <% misc.assert_EL_Exp("${not empty DC_d4_d2}", "NO TABLE FOUND from HCTRegulationList. ${sql2}" );  %>
        <c:set var = "sql" value = "${fn:replace(sql, '@DC_d4@', '@DC_d4_d2@')}" />
        <c:set target="${sqlParam}" property="DC_d4_d2"    value="${[ DC_d4_d2 ]}" />
    </c:if>

    <c:if test="${fn:contains(sql, '@DC_d4_d2@') and (not empty sqlParam.DC_d4_d2)}">
        <c:set var="DC_d4_d2"      value="${sqlParam.DC_d4_d2[0]}" />
        <%
            String patternstr= "^DC_\\d{4}_\\d{2}$";
            String DC_d4_d2= (String)pageContext.getAttribute("DC_d4_d2");
            if ( ! Pattern.matches( patternstr, DC_d4_d2) ){
                throw new java.lang.UnsupportedOperationException( "Table " + DC_d4_d2 + " does not exist, or access is not allowed." );
            }
        %>
        <c:set var = "sql" value = "${fn:replace(sql, '@DC_d4_d2@', DC_d4_d2)}" />
    </c:if>
    <%-- convert INT_d4 to INT_d4_d2 --%>
    <c:if test="${fn:contains(sql, '@INT_d4@') and (not empty sqlParam.INT_d4)}">
        <c:set var="sql2">
            SELECT  MAX(id) as INT_d4_d2 FROM INTRegulationList WHERE tn LIKE concat(:INT_d4,'%')
        </c:set>
        <% jdbx.executeQuery( "${sql2}",     "${sqlParam}", "rs2",     -1 );  %>
        <c:set var="INT_d4_d2"   value="${rs2.rows[0]['INT_d4_d2']}" />

        <% misc.assert_EL_Exp("${not empty INT_d4_d2}", "NO TABLE FOUND from INTRegulationList. ${sql2}" );  %>
        <c:set var = "sql" value = "${fn:replace(sql, '@INT_d4@', '@INT_d4_d2@')}" />
        <c:set target="${sqlParam}" property="INT_d4_d2"    value="${[ INT_d4_d2 ]}" />
    </c:if>

    <c:if test="${fn:contains(sql, '@INT_d4_d2@') and (not empty sqlParam.INT_d4_d2)}">
        <c:set var="INT_d4_d2"      value="${sqlParam.INT_d4_d2[0]}" />
        <%
            String patternstr= "^INT_\\d{4}_\\d{2}$";
            String INT_d4_d2= (String)pageContext.getAttribute("INT_d4_d2");
            if ( ! Pattern.matches( patternstr, INT_d4_d2) ){
                throw new java.lang.UnsupportedOperationException( "Table " + INT_d4_d2 + " does not exist, or access is not allowed." );
            }
        %>
        <c:set var = "sql" value = "${fn:replace(sql, '@INT_d4_d2@', INT_d4_d2)}" />
    </c:if>

    <c:choose>
        <c:when test="${sqlType eq 'SELECT'}" >
            <% jdbx.executeQuery( "${sql}",     "${sqlParam}", "rs",     -1 );  %>
        </c:when>
        <c:when test="${sqlType eq 'INSERT'}" >
            <% jdbx.executeInsert( "${sql}",    "${sqlParam}", "rowCount", "LAST_INSERT_ID" ); %>
        </c:when>
        <c:when test="${sqlType eq 'UPDATE'}" >
            <% jdbx.executeUpdate( "${sql}", "${sqlParam}", "rowCount" ); %>
        </c:when>
        <c:when test="${sqlType eq 'DELETE'}" >
            <% jdbx.executeUpdate( "${sql}", "${sqlParam}", "rowCount" );  %>
        </c:when>
        <c:when test="${sqlType eq 'MERGE'}" >
            <% jdbx.executeInsert( "${sql}", "${sqlParam}", "rowCount", "LAST_INSERT_ID" );   %>
        </c:when>
    </c:choose>

    <%-- remove rrmsaeskeyhex and rrmsinitvectorhex --%>
    <c:if test="${not empty sql_0}">
        <c:set var="sql_0" value="SET @rrms_aeskey=null, @rrms_initvector=null" />
        <% jdbx.executeUpdate( "${sql_0}", "${sqlParam_0}", "rowCount" ); %>
    </c:if>

</c:catch>


<%-- 依据SQL执行结果设定返回值 success 等 --%>
<c:set var="success"        value="${false}" />
<c:choose>
     <c:when test="${not empty e}">
        <c:set var="error" value="${e.toString()}" />
    </c:when>
    <c:otherwise>
        <c:set var="success"  value="${true}" />
    </c:otherwise>
</c:choose>


<%-- 输出Json结果 --%>
<c:choose>
    <c:when test="${sqlType eq 'SELECT'}" >
        <% json.output( "${param}", "${payloadJson}", "${success}", "${sql}",  "${sqlParam}", "${error}", "${rs}"  ); %>
    </c:when>
    <c:when test="${sqlType eq 'INSERT'}" >
        <% json.output( "${param}", "${payloadJson}", "${success}", "${sql}",  "${sqlParam}", "${error}", "${rowCount}", "${LAST_INSERT_ID}"  ); %>
    </c:when>
    <c:when test="${sqlType eq 'UPDATE'}" >
        <% json.output( "${param}", "${payloadJson}", "${success}", "${sql}",  "${sqlParam}", "${error}", "${rowCount}"  ); %>
    </c:when>
    <c:when test="${sqlType eq 'DELETE'}" >
        <% json.output( "${param}", "${payloadJson}", "${success}", "${sql}",  "${sqlParam}", "${error}", "${rowCount}"  ); %>
    </c:when>
    <c:when test="${sqlType eq 'MERGE'}" >
        <% json.output( "${param}", "${payloadJson}", "${success}", "${sql}",  "${sqlParam}", "${error}", "${rowCount}", "${LAST_INSERT_ID}"  ); %>
    </c:when>
    <c:otherwise>
        <% json.output( "${param}", "${payloadJson}", "${success}", "${sql}",  "${sqlParam}", "${error}"  ); %>
    </c:otherwise>
</c:choose>

<c:if test="${not success}">
<c:catch var="e">
    <%-- insert rrmslog.errors table --%>
    <c:set var="sql3">
        INSERT INTO rrmslog.errors
                (  requestServerName,  requestURI,  requestQueryString,  sqlStatement,  errorMessage,  errorDate,  loginUser)
          values( :requestServerName, :requestURI, :requestQueryString, :sqlStatement, :errorMessage,      now(), :user_id   );
    </c:set>
    <c:set target="${sqlParam}" property="requestServerName"  value="${pageContext.request.serverName}" />
    <c:set target="${sqlParam}" property="requestURI"         value="${pageContext.request.requestURI}" />
    <c:set target="${sqlParam}" property="requestQueryString" value="${pageContext.request.queryString}" />
    <c:set target="${sqlParam}" property="sqlStatement"       value="${sql}" />
    <c:set target="${sqlParam}" property="errorMessage"       value="${error}" />
    <c:set target="${sqlParam}" property="user_id"            value="${whoami.user_id}" />
   
    <%-- 执行 SQL --%>
    <% jdbx.executeInsert( "${sql3}",    "${sqlParam}", "rowCount", "LAST_INSERT_ID" ); %>
</c:catch>
</c:if>

<% jdbx.closeConnection(); %>

<% 
    JSONObject info = new JSONObject();
    info.put("success",     pageContext.getAttribute("success") );
    info.put("error",       pageContext.getAttribute("error")   );
    new APILog().append( pageContext, info.toString());

    new APILog().end( pageContext ); 
%>