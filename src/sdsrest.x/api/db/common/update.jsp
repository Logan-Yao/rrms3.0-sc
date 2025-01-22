<%@ include file="/sdsrest/inc/std_header.jsp" %>
<%@ include file="/sdsrest/inc/jdbx.jsp" %>
<%@ include file="/sdsrest/inc/json.jsp" %>
<%@ include file="/sdsrest/inc/misc.jsp" %>

<%  Json json = new Json(pageContext); %>

<%-- 如有错误，捕获到e中 --%>
<c:catch var="e">
    <%
        new Misc(pageContext).assert_DMLOperation("update", (String)pageContext.getAttribute("TABLE_SCHEMA"), (String)pageContext.getAttribute("TABLE_NAME") );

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
                    WHEN COLUMN_NAME ='createby'                            THEN 'CREATEBY'
                    WHEN COLUMN_NAME ='createon' AND data_type = 'datetime' THEN 'CREATEON'
                    WHEN COLUMN_NAME ='updateby'                            THEN 'UPDATEBY'
                    WHEN COLUMN_NAME ='updateon' AND data_type = 'datetime' THEN 'UPDATEON'
                    WHEN EXTRA like '%auto_increment%'                      THEN  'AUTO_INCREMENT'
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
            System Controled Updatable Columns : UPDATEON, UPDATEBY, 
            Usual Updatable Columns
        --%>
        <c:choose>
            <c:when test="${'Y' eq r['PRIMARY_KEY']}" >
                <c:set target="${priColumns}" property="${k}"  value="${k}" />
            </c:when>
            <c:when test="${sp eq 'CREATEON'}" >
				<%--  Non-Updateable --%>
            </c:when>
            <c:when test="${sp eq 'CREATEBY'}" >
				<%--  Non-Updateable --%>
            </c:when>            
            <c:when test="${sp eq 'UPDATEON'}" >
                <c:set var="UPDATEON_COLUMN" value="${k}" />
            </c:when>
            <c:when test="${sp eq 'UPDATEBY'}" >
                <c:set target="${updColumns}" property="${k}"  value="${k}" />
            </c:when>
            <c:when test="${jr.containsKey(k)}" >
                <c:set target="${updColumns}" property="${k}"  value="${k}" />
            </c:when>
        </c:choose>

        <%-- get all column values except UPDATEBY which is set by program --%>
        <c:choose>
            <c:when test="${sp eq 'UPDATEBY'}" >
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
