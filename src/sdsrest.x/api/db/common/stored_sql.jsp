<%@ include file="/sdsrest/inc/std_header.jsp" %>
<%@ include file="/sdsrest/inc/jdbx.jsp" %>
<%@ include file="/sdsrest/inc/json.jsp" %>
<%@ include file="/sdsrest/inc/misc.jsp" %>
<%@ page import="java.util.regex.*" %>

<%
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

    Misc misc = new Misc(pageContext);
%>

<%-- 如有错误，捕获到e中 --%>
<c:catch var="e">
    <%
        json.getBodyRawJson("payloadText", "payloadJson" );
        json.toMap("${payloadJson}", "jr" );
    %>

    <%-- query stored_sql table --%>
    <c:set var="sql">
        SELECT sqlStatement, upper(sqlType) sqlType, upper(publicFlag) publicFlag
          FROM sds.stored_sql
         WHERE  id = :SQL_ID
    </c:set>

    <% misc.assert_EL_Exp("${not empty param.SQL_ID}", "SQL_ID is required." ); %>
    <c:set target="${sqlParam}" property="SQL_ID"    value="${[ param.SQL_ID ]}" />

    <%-- 执行 SQL --%>
    <% jdbx.executeQuery( "${sql}",     "${sqlParam}", "rs",     -1 );  %>
    <% misc.assert_EL_Exp("${rs.rowCount eq 1}", "NO_DATA_FOUND" );  %>

    <c:set var="publicFlag"   value="${rs.rows[0]['publicFlag']}" />
    <c:if test="${ empty sessionScope.userid }">
        <% misc.assert_EL_Exp("${publicFlag eq 'Y'}", "Please login first. The stored sql is not for public." ); %>
    </c:if>

    <c:set var="sql"      value="${rs.rows[0]['sqlStatement']}" />
    <c:set var="sqlType"  value="${rs.rows[0]['sqlType']}" />

    <% misc.assert_EL_Exp("${not empty sql}"   , "sqlStatement is empty" ); %>
    <% misc.assert_EL_Exp("${sqlType eq 'SELECT' or  sqlType eq 'INSERT' or  sqlType eq 'UPDATE' or  sqlType eq 'DELETE' or  sqlType eq 'MERGE'}"   , "invalid sqlType" ); %>




    <% sqlParam.clear(); %>
    <c:forEach var="p" items="${jr}">
        <c:set target="${sqlParam}" property="${p.key}"    value="${[ p.value ]}" />
    </c:forEach>
    <c:set target="${sqlParam}" property="userid"  value="${ not empty sessionScope.userid ? sessionScope.userid : 'whoami?'}" />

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
        <c:set var="errorMessage" value="${e.toString()}" />
    </c:when>
    <c:otherwise>
        <c:set var="success"  value="${true}" />
    </c:otherwise>
</c:choose>


<%-- 输出Json结果 --%>
<c:choose>
    <c:when test="${sqlType eq 'SELECT'}" >
        <% json.output( "${param}", "${payloadJson}", "${success}", "${sql}",  "${sqlParam}", "${errorMessage}", "${rs}"  ); %>
    </c:when>
    <c:when test="${sqlType eq 'INSERT'}" >
        <% json.output( "${param}", "${payloadJson}", "${success}", "${sql}",  "${sqlParam}", "${errorMessage}", "${rowCount}", "${LAST_INSERT_ID}"  ); %>
    </c:when>
    <c:when test="${sqlType eq 'UPDATE'}" >
        <% json.output( "${param}", "${payloadJson}", "${success}", "${sql}",  "${sqlParam}", "${errorMessage}", "${rowCount}"  ); %>
    </c:when>
    <c:when test="${sqlType eq 'DELETE'}" >
        <% json.output( "${param}", "${payloadJson}", "${success}", "${sql}",  "${sqlParam}", "${errorMessage}", "${rowCount}"  ); %>
    </c:when>
    <c:when test="${sqlType eq 'MERGE'}" >
        <% json.output( "${param}", "${payloadJson}", "${success}", "${sql}",  "${sqlParam}", "${errorMessage}", "${rowCount}", "${LAST_INSERT_ID}"  ); %>
    </c:when>
    <c:otherwise>
        <% json.output( "${param}", "${payloadJson}", "${success}", "${sql}",  "${sqlParam}", "${errorMessage}"  ); %>
    </c:otherwise>
</c:choose>

<c:if test="${not success}">
<c:catch var="e">
    <%-- insert rrmslog.errors table --%>
    <c:set var="sql3">
        INSERT INTO rrmslog.errors
                (  requestServerName,  requestURI,  requestQueryString,  sqlStatement,  errorMessage,  errorDate,  loginUser)
          values( :requestServerName, :requestURI, :requestQueryString, :sqlStatement, :errorMessage,      now(), :userid   );
    </c:set>
    <c:set target="${sqlParam}" property="requestServerName"  value="${pageContext.request.serverName}" />
    <c:set target="${sqlParam}" property="requestURI"         value="${pageContext.request.requestURI}" />
    <c:set target="${sqlParam}" property="requestQueryString" value="${pageContext.request.queryString}" />
    <c:set target="${sqlParam}" property="sqlStatement"       value="${sql}" />
    <c:set target="${sqlParam}" property="errorMessage"       value="${errorMessage}" />
    <c:set target="${sqlParam}" property="userid"  value="${ not empty sessionScope.userid ? sessionScope.userid : ''}" />
   
    <%-- 执行 SQL --%>
    <% jdbx.executeInsert( "${sql3}",    "${sqlParam}", "rowCount", "LAST_INSERT_ID" ); %>
</c:catch>
</c:if>

<% jdbx.closeConnection(); %>