<%@ include file="/sdsrest/inc/std_header.jspf" %>
<%@ include file="/sdsrest/inc/jdbx.jspf" %>
<%@ include file="/sdsrest/inc/json.jspf" %>
<%@ include file="/sdsrest/inc/misc.jspf" %>

<c:if test="${empty whoami}"> <c:import url="/whoami.jsp" var="whoami_out" /> </c:if>

<%  
    Json json = new Json(pageContext);  
    Jdbx jdbx = new Jdbx(pageContext); 
    jdbx.bHoldConn = true;
    jdbx.getConnection().setAutoCommit(false);
%>
<%-- 如有错误，捕获到e中 --%>
<c:catch var="e">

    <%
        new Misc(pageContext).assert_DMLOperation("merge", (String)pageContext.getAttribute("TABLE_SCHEMA"), (String)pageContext.getAttribute("TABLE_NAME") );

        Object jResult = json.getBodyRawJson2("payloadText", "payloadJson" );
        if ( jResult instanceof JSONArray ){
            json.toList( "${payloadJson}", "payloadJsonList" );
        }else{
            List<Object> payloadJsonList = new ArrayList<Object>();
            payloadJsonList.add(0, jResult);
            pageContext.setAttribute( "payloadJsonList", payloadJsonList ); 
        }
        pageContext.setAttribute( "payloadJson", null );    // erase payloadJson
    %>

<c:forEach items="${payloadJsonList}" var="payloadJson">
    
    <%  json.toMap("${payloadJson}", "jr" ); 

        Map<String, Object> sqlParam = new LinkedHashMap <>();
        pageContext.setAttribute( "sqlParam", sqlParam );

        Map<String, Object> priColumns = new LinkedHashMap <>();
        pageContext.setAttribute( "priColumns", priColumns );

        Map<String, Object> updColumns = new LinkedHashMap <>();
        pageContext.setAttribute( "updColumns", updColumns );
		
    %>

    <%-- get column information --%>
    <c:set var="sql">
        SELECT  COLUMN_NAME, 
                CASE
                    WHEN COLUMN_NAME ='createby'                            THEN 'CREATEBY'
                    WHEN COLUMN_NAME ='createon' AND data_type = 'datetime' THEN 'CREATEON'
                    WHEN COLUMN_NAME ='updateby'                            THEN 'UPDATEBY'
                    WHEN COLUMN_NAME ='updateon' AND data_type = 'datetime' THEN 'UPDATEON'
                    WHEN EXTRA like '%auto_increment%'                      THEN  'AUTO_INCREMENT'
                END SPECIAL_COLUMN,
				IF( COLUMN_KEY like '%PRI%', 'Y', 'N') PRIMARY_KEY 
          FROM  INFORMATION_SCHEMA.COLUMNS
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
        <c:if test="${jr.containsKey(k)}" >
            <c:set target="${sqlParam}" property="${k}"  value="${[ jr.get(k) ]}" />
        </c:if>

        <c:set var="sp" value="${r['SPECIAL_COLUMN']}" />
        <c:choose>
            <c:when test="${empty sp}" >
                <% /* do nothing for a normal data column */ %>
            </c:when>
            <c:when test="${sp eq 'CREATEBY'}" >
                <c:set target="${sqlParam}" property="${k}"  value="${ not empty sessionScope.userid ? sessionScope.userid : 'whoami?'}" />
            </c:when>
            <c:when test="${sp eq 'UPDATEBY'}" >
                <c:set target="${sqlParam}" property="${k}"  value="${ not empty sessionScope.userid ? sessionScope.userid : 'whoami?'}" />
            </c:when>
            <c:when test="${sp eq 'CREATEON'}" >
                <c:set var="CREATEON_COLUMN" value="${k}" />
            </c:when>
            <c:when test="${sp eq 'UPDATEON'}" >
                <c:set var="UPDATEON_COLUMN" value="${k}" />
            </c:when>
            <c:when test="${sp eq 'AUTO_INCREMENT'}" >
                <c:set var="AUTO_INCREMENT_COLUMN" value="${k}" />
            </c:when>
        </c:choose>
		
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
                <c:set var="UPDATEON_COLUMN2" value="${k}" />
            </c:when>
            <c:when test="${sp eq 'UPDATEBY'}" >
                <c:set target="${updColumns}" property="${k}"  value="${k}" />
            </c:when>
            <c:when test="${jr.containsKey(k)}" >
                <c:set target="${updColumns}" property="${k}"  value="${k}" />
            </c:when>
        </c:choose>
		
    </c:forEach>    

    <%-- build SQL command --%>
    <c:set var="fields" value="" />
    <c:set var="values" value="" />
    <c:set var="setClause" value="" />

	<%-- for insert --%>
    <c:forEach var="c" items="${sqlParam}">
        <c:set var="fields" value="${fields}${(empty fields) ? ' ' : ' , '}${c.key}" />
        <c:set var="values" value="${values}${(empty values) ? ':' : ' ,:'}${c.key}" />
    </c:forEach>

    <c:if test="${not empty CREATEON_COLUMN}" >
        <c:set var="fields" value="${fields}${(empty fields) ? ' ' : ' , '}${CREATEON_COLUMN}" />
        <c:set var="values" value="${values}${(empty values) ? ':' : ' , '} SYSDATE() " />
    </c:if>

    <c:if test="${not empty UPDATEON_COLUMN}" >
        <c:set var="fields" value="${fields}${(empty fields) ? ' ' : ' , '}${UPDATEON_COLUMN}" />
        <c:set var="values" value="${values}${(empty values) ? ':' : ' , '} SYSDATE() " />
    </c:if>

	<%-- for update --%>
    <c:forEach var="c" items="${updColumns}">
        <c:set var="setClause"   value="${setClause}   ${(empty setClause)   ? ' ' : '  ,  '}${c.key} = :${c.key}" />
    </c:forEach>

    <c:if test="${not empty UPDATEON_COLUMN}" >
        <c:set var="setClause"   value="${setClause}   ${(empty setClause)   ? ' ' : '  ,  '}${UPDATEON_COLUMN} = SYSDATE()" />
    </c:if>	

    <c:set var="rs" value="${null}" />
    <c:set var="SCHEMA_DOT_TABLE" value="${TABLE_NAME}"></c:set>
    <c:if test="${not empty TABLE_SCHEMA}">
        <c:set var="SCHEMA_DOT_TABLE" value="${TABLE_SCHEMA}.${TABLE_NAME}"></c:set>
    </c:if>
    <c:set var="sql">
        INSERT INTO ${SCHEMA_DOT_TABLE} ( ${fields} ) 
                           VALUES ( ${values} )
		ON DUPLICATE KEY UPDATE	${setClause}
    </c:set>

    <%
        jdbx.executeInsert( "${sql}", "${sqlParam}", "rowCount", "LAST_INSERT_ID" );
    %>

    <%-- rowCount=1 insert, =2 update --%>
    <c:choose>
        <c:when test="${rowCount eq 2}" >
            <c:set var="LAST_INSERT_ID" value="${null}" />
        </c:when>
        <c:when test="${empty AUTO_INCREMENT_COLUMN}" >
            <c:set var="LAST_INSERT_ID" value="${null}" />
        </c:when>
    </c:choose>

</c:forEach>
</c:catch>


<%-- 依据SQL执行结果设定返回值 success 等 --%>
<c:set var="success"        value="${false}" />
<c:choose>
     <c:when test="${not empty e}">
        <c:set var="error" value="${e.toString()}" />
        <% jdbx.getConnection().rollback(); %>
    </c:when>
    <c:otherwise>
        <c:set var="success"  value="${true}" />
        <% jdbx.getConnection().commit(); %>
    </c:otherwise>
</c:choose>


<%-- 输出Json结果 --%>
<%
    jdbx.getConnection().setAutoCommit(true);
    jdbx.bHoldConn=false;
    jdbx.closeConnection();
    json.output( "${param}", "${payloadText}", "${payloadJson}", "${success}", "${sql}",  "${sqlParam}", "${error}", "${rowCount}", "${LAST_INSERT_ID}"  );
%>

