<%@ include file="/sdsrest/inc/std_header.jspf" %>
<%@ include file="/sdsrest/inc/jdbx.jspf" %>
<%@ include file="/sdsrest/inc/json.jspf" %>
<%@ include file="/sdsrest/inc/misc.jspf" %>
<%@ include file="/sdsrest/inc/log.jspf" %>

<c:if test="${empty whoami}"> <c:import url="/whoami.jsp" var="whoami_out" /> </c:if>

<%  Json json = new Json(pageContext); %>

<%-- 如有错误，捕获到e中 --%>
<c:catch var="e">
    <%
        pageContext.setAttribute( "userid" , request.getRemoteUser() );

        if ( null==pageContext.getAttribute("payloadJson", PageContext.REQUEST_SCOPE) ) {
            json.getBodyRawJson("payloadText", "payloadJson" );
        }
        json.toMap("${payloadJson}", "jr" );
        
        new APILog().start( pageContext, (String)pageContext.getAttribute("payloadText", PageContext.REQUEST_SCOPE) ); 

        new Misc(pageContext).assert_Boolean( !"fnd".equalsIgnoreCase((String)pageContext.getAttribute("TABLE_SCHEMA")), "prohibited operation on fnd schema");
                
        Map<String, Object> sqlParam = new LinkedHashMap <>();
        pageContext.setAttribute( "sqlParam", sqlParam );

        Map<String, Object> priColumns = new LinkedHashMap <>();
        pageContext.setAttribute( "priColumns", priColumns );

        Map<String, Object> updColumns = new LinkedHashMap <>();
        pageContext.setAttribute( "updColumns", updColumns );

        Map<String, Object> castSuffix = new LinkedHashMap <>();
        pageContext.setAttribute( "castSuffix", castSuffix );

        Jdbx jdbx = new Jdbx(pageContext); 

    %>


    <%-- get column information --%>
    <c:set var="sql">
        SELECT  c.column_name, c.data_type,  pk.primary_key,
        CASE
            WHEN c.COLUMN_NAME ='organization_id' AND c.data_type = 'uuid'               THEN 'organization_id'
            WHEN c.COLUMN_NAME ='created_by'      AND c.data_type = 'uuid'               THEN 'created_by'
            WHEN c.COLUMN_NAME ='updated_by'      AND c.data_type = 'uuid'               THEN 'updated_by'
            WHEN c.COLUMN_NAME ='created_by'      AND c.data_type!= 'uuid'               THEN 'created_by_email'
            WHEN c.COLUMN_NAME ='updated_by'      AND c.data_type!= 'uuid'               THEN 'updated_by_email'            
            WHEN c.COLUMN_NAME ='created_at'      AND c.data_type like 'timestamp%'      THEN 'created_at'
            WHEN c.COLUMN_NAME ='updated_at'      AND c.data_type like 'timestamp%'      THEN 'updated_at'
        END SPECIAL_COLUMN
        FROM  information_schema.columns   c
        LEFT JOIN
        (
          SELECT c.column_name,  'Y' as primary_key
            FROM information_schema.table_constraints tc 
        --  JOIN information_schema.constraint_column_usage AS ccu USING (constraint_schema, constraint_name) 
            JOIN             public.constraint_column_usage AS ccu USING (constraint_schema, constraint_name) 
            JOIN information_schema.columns                 AS c 
              ON c.table_schema = tc.constraint_schema
             AND tc.table_name  = c.table_name 
             AND ccu.column_name = c.column_name
           WHERE tc.constraint_type = 'PRIMARY KEY' 
             AND tc.table_schema = (case when :TABLE_SCHEMA='' then current_schema() else :TABLE_SCHEMA end)
             AND tc.table_name = :TABLE_NAME	
        ) pk	
        ON pk.column_name = c.column_name
      WHERE
              c.table_schema = (case when :TABLE_SCHEMA='' then current_schema() else :TABLE_SCHEMA end)
         AND  c.table_name   = :TABLE_NAME
       ORDER BY c.ordinal_position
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

        <c:if test="${fn:contains('uuid,json',r['data_type'])}">
            <c:set target="${castSuffix}" property="${k}"  value="::${r['data_type']}" />
        </c:if>

        <%-- 
            Primary Columns 
            System Controled Updatable Columns : UPDATEON, UPDATEBY, 
            Usual Updatable Columns
        --%>
        <c:choose>
            <c:when test="${'Y' eq r['PRIMARY_KEY']}" >
                <c:set target="${priColumns}" property="${k}"  value="${k}" />
            </c:when>
            <c:when test="${sp eq 'created_at'}" >
				<%--  Non-Updatable --%>
            </c:when>
            <c:when test="${sp eq 'created_by'}" >
				<%--  Non-Updatable --%>
            </c:when>            
            <c:when test="${sp eq 'created_by_email'}" >
				<%--  Non-Updatable --%>
            </c:when>
            <c:when test="${sp eq 'updated_at'}" >
                <c:set var="UPDATED_AT_COLUMN" value="${k}" />
            </c:when>
            <c:when test="${sp eq 'updated_by'}" >
                <c:set target="${updColumns}" property="${k}"  value="${k}" />
            </c:when>
            <c:when test="${sp eq 'updated_by_email'}" >
                <c:set target="${updColumns}" property="${k}"  value="${k}" />
            </c:when>
            <c:when test="${jr.containsKey(k)}" >
                <c:set target="${updColumns}" property="${k}"  value="${k}" />
            </c:when>
        </c:choose>

        <%-- get all column values except "updated_by" which is set by program --%>
        <c:choose>
            <c:when test="${jr.containsKey(k)}" >
                <c:set target="${sqlParam}" property="${k}"  value="${[ jr.get(k) ]}" />
            </c:when>            
            <c:when test="${sp eq 'updated_by'}" >
                <c:set target="${sqlParam}" property="${k}"  value="${whoami.user_id}" />
            </c:when>
            <c:when test="${sp eq 'updated_by_email'}" >
                <c:set target="${sqlParam}" property="${k}"  value="${whoami.email}" />
            </c:when>                
        </c:choose>

    </c:forEach>    

    <c:forEach var="c" items="${updColumns}">
        <c:set var="setClause"   value="${setClause}   ${(empty setClause)   ? ' ' : '  ,  '}${c.key} = :${c.key}${castSuffix[c.key]}" />
    </c:forEach>

    <c:if test="${not empty UPDATED_AT_COLUMN}" >
        <c:set var="setClause"   value="${setClause}   ${(empty setClause)   ? ' ' : '  ,  '}${UPDATED_AT_COLUMN} = current_timestamp" />
    </c:if>

    <c:forEach var="c" items="${priColumns}">
        <c:set var="whereClause" value="${whereClause} ${(empty whereClause) ? ' ' : ' AND '}${c.key} = :${c.key}${castSuffix[c.key]}" />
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

<% 
    JSONObject info = new JSONObject();
    info.put("success",     pageContext.getAttribute("success") );
    info.put("rowCount",    pageContext.getAttribute("rowCount")   );    
    info.put("error",       pageContext.getAttribute("error")   );
    new APILog().append( pageContext, info.toString());

    new APILog().end( pageContext ); 
%>
