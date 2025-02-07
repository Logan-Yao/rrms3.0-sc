<%@ include file="/sdsrest/inc/std_header.jspf" %>
<%@ include file="/sdsrest/inc/jdbx.jspf" %>
<%@ include file="/sdsrest/inc/json.jspf" %>
<%@ include file="/sdsrest/inc/misc.jspf" %>
<%@ page import="java.util.regex.*" %>

<c:if test="${(empty whoami) or (whoami.JSESSIONIDSSO ne cookie.JSESSIONIDSSO.value)}"> <c:import url="/whoami.jsp" var="whoami_out" /> </c:if>

<%
    Json json = new Json(pageContext);

    Jdbx jdbx = new Jdbx(pageContext);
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
        Map<String, Object> jr = (Map<String, Object>)pageContext.getAttribute("jr");

        Map<String, JSONArray> loopValues = new LinkedHashMap<>();
        Integer loopLength = 0;
        for (Map.Entry<String, Object> entry : jr.entrySet()) {
            if ( entry.getValue() instanceof org.json.JSONArray ){
                org.json.JSONArray a = (JSONArray) entry.getValue();
                loopValues.put( entry.getKey(),  a );
                if ( loopLength<=0 ){
                    loopLength= a.length();
                }else if ( loopLength != a.length() ){
                    throw new RuntimeException("JSONArray lengths are NOT consistent");
                }
            }
        }
        pageContext.setAttribute( "loopValues", loopValues );
        pageContext.setAttribute( "loopLength", loopLength );
	    misc.assert_Boolean( ! loopValues.isEmpty(), "Array is required in json data" );
	    misc.assert_Boolean(   loopLength>0,         "empty array in json data" );
    %>

    <%-- query stored_sql table --%>
    <c:set var="sql">
        SELECT sqlStatement, upper(sqlType) sqlType
          FROM sds.stored_sql
         WHERE  id = :SQL_ID
    </c:set>

  	<% misc.assert_EL_Exp("${not empty param.SQL_ID}", "SQL_ID is required." ); %>
    <c:set target="${sqlParam}" property="SQL_ID"    value="${[ param.SQL_ID ]}" />

    <%-- 执行 SQL --%>
    <% jdbx.executeQuery( "${sql}",     "${sqlParam}", "rs",     -1 );  %>
    <% misc.assert_EL_Exp("${rs.rowCount eq 1}", "NO_DATA_FOUND" );  %>

    <c:set var="sqlOrg"	  value="${rs.rows[0]['sqlStatement']}" />
    <c:set var="sql"      value="${rs.rows[0]['sqlStatement']}" />
    <c:set var="sqlType"  value="${rs.rows[0]['sqlType']}" />

    <% misc.assert_EL_Exp("${not empty sql}"   , "sqlStatement is empty" ); %>
    <% misc.assert_EL_Exp("${sqlType eq 'SELECT'}"   , "invalid sqlType. sqlType must be 'SELECT'" ); %>

    <c:set var="rs" value="${null}" />

    <c:forEach var = "loopIndex" begin = "0" end = "${loopLength-1}" step="1">

        <% sqlParam.clear(); %>
        <c:forEach var="p" items="${jr}">
            <c:set target="${sqlParam}" property="${p.key}"    value="${[ p.value ]}" />
        </c:forEach>
        <c:forEach var="p" items="${loopValues}">
            <c:set target="${sqlParam}" property="${p.key}"    value="${[ p.value.get(loopIndex) ]}" />
        </c:forEach>
        <c:set target="${sqlParam}" property="userid"  value="${ not empty sessionScope.userid ? sessionScope.userid : 'whoami?'}" />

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
        
        <c:if test="${fn:contains(sqlOrg, '@DC_d4_d2@') and (not empty sqlParam.DC_d4_d2)}">
            <c:set var="DC_d4_d2"	   value="${sqlParam.DC_d4_d2[0]}" />
            <%
                String patternstr= "^DC_\\d{4}_\\d{2}$";
                String DC_d4_d2= (String)pageContext.getAttribute("DC_d4_d2");
                if ( ! Pattern.matches( patternstr, DC_d4_d2) ){
                    throw new java.lang.UnsupportedOperationException( "Table " + DC_d4_d2 + " does not exist, or access is not allowed." );
                }
            %>
	    <c:set var = "sql" value = "${fn:replace(sqlOrg, '@DC_d4_d2@', DC_d4_d2)}" />
        </c:if>

        <c:choose>
            <c:when test="${sqlType eq 'SELECT'}" >
                <% jdbx.executeQuery( "${sql}",     "${sqlParam}", "rs_item",     -1 );  %>
            </c:when>
        </c:choose>

        <c:if test="${not empty rs}">
            <%
                com.honeycomb_tr.ResultImpl2 rs=(ResultImpl2)pageContext.getAttribute("rs");
                rs.append( (ResultImpl2)pageContext.getAttribute("rs_item") );
            %>    
        </c:if>

        <c:if test="${empty rs}">
            <c:set var="rs" value="${rs_item}" />
        </c:if>
    
    </c:forEach>

</c:catch>


<%-- 依据SQL执行结果设定返回值 success 等 --%>
<c:set var="success"        value="${false}" />
<c:choose>
     <c:when test="${not empty e}">
        <c:set var="error" value="${e.toString()}" />
        <% 
            Exception e = (Exception)pageContext.getAttribute("e");
            e.printStackTrace(); 
        %>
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
    <c:otherwise>
        <% json.output( "${param}", "${payloadJson}", "${success}", "${sql}",  "${sqlParam}", "${error}"  ); %>
    </c:otherwise>
</c:choose>

<% jdbx.closeConnection(); %>
