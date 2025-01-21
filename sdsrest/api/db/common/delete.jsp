<%@ include file="/sdsrest/inc/std_header.jsp" %>
<%@ include file="/sdsrest/inc/jdbx.jsp" %>
<%@ include file="/sdsrest/inc/json.jsp" %>
<%@ include file="/sdsrest/inc/misc.jsp" %>

<%  Json json = new Json(pageContext); %>

<%-- 如有错误，捕获到e中 --%>
<c:catch var="e">
    <%
        new Misc(pageContext).assert_DMLOperation("delete", (String)pageContext.getAttribute("TABLE_SCHEMA"), (String)pageContext.getAttribute("TABLE_NAME") );

        json.getBodyRawJson("payloadText", "payloadJson" );
        json.toMap("${payloadJson}", "jr" );

        Map<String, Object> sqlParam = new LinkedHashMap <>();
        pageContext.setAttribute( "sqlParam", sqlParam );

        Map<String, Object> priColumns = new LinkedHashMap <>();
        pageContext.setAttribute( "priColumns", priColumns );

        Jdbx jdbx = new Jdbx(pageContext); 
    %>

    <%-- get column information --%>
    <c:set var="sql">
        SELECT COLUMN_NAME, 
               IF( COLUMN_KEY like '%PRI%', 'Y', 'N') PRIMARY_KEY 
          FROM INFORMATION_SCHEMA.COLUMNS
         WHERE  table_catalog = 'def'
           AND  table_schema = IF( :TABLE_SCHEMA ='', DATABASE(), :TABLE_SCHEMA ) 
           AND  table_name = :TABLE_NAME
         ORDER BY ORDINAL_POSITION
    </c:set>

    <c:set target="${sqlParam}" property="TABLE_SCHEMA"  value="${TABLE_SCHEMA}" />
    <c:set target="${sqlParam}" property="TABLE_NAME"    value="${TABLE_NAME}" />

    <%-- 执行 SQL --%>
    <%
     jdbx.executeQuery( "${sql}",     "${sqlParam}", "rs",     -1 );
     sqlParam.clear();
    %> 

    <c:forEach items="${rs.rows}" var="r">
        <c:set var="k" value="${r['COLUMN_NAME']}" />

        <%-- focus on Primary columns when delete --%>
        <c:if test="${'Y' eq r['PRIMARY_KEY']}" >
            <c:set target="${priColumns}" property="${k}"  value="${k}" />
            <c:if test="${jr.containsKey(k)}" >
                <c:set target="${sqlParam}" property="${k}"  value="${[ jr.get(k) ]}" />
            </c:if>
        </c:if>

    </c:forEach>    

    <c:forEach var="c" items="${priColumns}">
        <c:set var="whereClause" value="${whereClause} ${(empty whereClause) ? ' ' : ' AND '}${c.key} = :${c.key}" />
    </c:forEach>

    <c:set var="rs" value="${null}" />
    <c:set var="SCHEMA_DOT_TABLE" value="${TABLE_NAME}"></c:set>
    <c:if test="${not empty TABLE_SCHEMA}">
        <c:set var="SCHEMA_DOT_TABLE" value="${TABLE_SCHEMA}.${TABLE_NAME}"></c:set>
    </c:if>
    <c:set var="sql">
        DELETE FROM ${SCHEMA_DOT_TABLE} 
         WHERE ${whereClause}
    </c:set>

    <%
        new Jdbx(pageContext).executeUpdate( "${sql}", "${sqlParam}", "rowCount" );
    %>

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
<%
    json.output( "${param}", "${payloadText}", "${payloadJson}", "${success}", "${sql}",  "${sqlParam}", "${errorMessage}", "${rowCount}"  );
%>
