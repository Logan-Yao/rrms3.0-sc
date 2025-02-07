<%@ include file="/sdsrest/inc/std_header.jspf" %>
<%@ include file="/sdsrest/inc/jdbx.jspf" %>
<%@ include file="/sdsrest/inc/json.jspf" %>
<%@ include file="/sdsrest/inc/misc.jspf" %>

<c:if test="${(empty whoami) or (whoami.JSESSIONIDSSO ne cookie.JSESSIONIDSSO.value)}"> <c:import url="/whoami.jsp" var="whoami_out" /> </c:if>

<%  Json json = new Json(pageContext); %>

<%-- 如有错误，捕获到e中 --%>
<c:catch var="e">
    <%
        new Misc(pageContext).assert_DMLOperation("softdelete", (String)pageContext.getAttribute("TABLE_SCHEMA"), (String)pageContext.getAttribute("TABLE_NAME") );

        json.getBodyRawJson("payloadText", "payloadJson" );
        json.toMap("${payloadJson}", "jr" );

        Map<String, Object> sqlParam = new LinkedHashMap <>();
        pageContext.setAttribute( "sqlParam", sqlParam );

        Map<String, Object> priColumns = new LinkedHashMap <>();
        pageContext.setAttribute( "priColumns", priColumns );

        Map<String, Object> updColumns = new LinkedHashMap <>();
        pageContext.setAttribute( "updColumns", updColumns );

        Jdbx jdbx = new Jdbx(pageContext); 
    %>


    <%-- get column information --%>
    <c:set var="sql">
        SELECT COLUMN_NAME, 
                CASE
                    WHEN COLUMN_NAME ='deleteby'                            THEN 'DELETEBY'
                    WHEN COLUMN_NAME ='deleteon' AND data_type = 'datetime' THEN 'DELETEON'
                END SPECIAL_COLUMN,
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
        <c:set var="k"  value="${r['COLUMN_NAME']}" />
        <c:set var="sp" value="${r['SPECIAL_COLUMN']}" />

        <%-- 
            Primary Columns 
            System Controled Updatable Columns : DELETEON, DELETEBY, 
        --%>
        <c:choose>
            <c:when test="${'Y' eq r['PRIMARY_KEY']}" >
                <c:set target="${priColumns}" property="${k}"  value="${k}" />
            </c:when>
            <c:when test="${sp eq 'DELETEON'}" >
                <c:set var="UPDATEON_COLUMN" value="${k}" />
            </c:when>
            <c:when test="${sp eq 'DELETEBY'}" >
                <c:set target="${updColumns}" property="${k}"  value="${k}" />
            </c:when>
        </c:choose>

        <%-- get all column values except UPDATEBY which is set by program --%>
        <c:choose>
            <c:when test="${sp eq 'DELETEBY'}" >
                <c:set target="${sqlParam}" property="${k}"  value="${ not empty sessionScope.userid ? sessionScope.userid : 'whoami?'}" />
            </c:when>        
            <c:when test="${jr.containsKey(k)}" >
                <c:set target="${sqlParam}" property="${k}"  value="${[ jr.get(k) ]}" />
            </c:when>
        </c:choose>

    </c:forEach>    

    <c:forEach var="c" items="${updColumns}">
        <c:set var="setClause"   value="${setClause}   ${(empty setClause)   ? ' ' : '  ,  '}${c.key} = :${c.key}" />
    </c:forEach>

    <c:if test="${not empty UPDATEON_COLUMN}" >
        <c:set var="setClause"   value="${setClause}   ${(empty setClause)   ? ' ' : '  ,  '}${UPDATEON_COLUMN} = SYSDATE()" />
    </c:if>

    <c:forEach var="c" items="${priColumns}">
        <c:set var="whereClause" value="${whereClause} ${(empty whereClause) ? ' ' : ' AND '}${c.key} = :${c.key}" />
    </c:forEach>

    <c:set var="rs" value="${null}" />
    <c:set var="SCHEMA_DOT_TABLE" value="${TABLE_NAME}"></c:set>
    <c:if test="${not empty TABLE_SCHEMA}">
        <c:set var="SCHEMA_DOT_TABLE" value="${TABLE_SCHEMA}.${TABLE_NAME}"></c:set>
    </c:if>
    <c:set var="sql">
        UPDATE ${SCHEMA_DOT_TABLE}
           SET ${setClause}  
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
        <c:set var="error" value="${e.toString()}" />
    </c:when>
    <c:otherwise>
        <c:set var="success"  value="${true}" />
    </c:otherwise>
</c:choose>



<%-- 输出Json结果 --%>
<%
    json.output( "${param}", "${payloadText}", "${payloadJson}", "${success}", "${sql}",  "${sqlParam}", "${error}", "${rowCount}"  );
%>
