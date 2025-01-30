<%@ include file="/sdsrest/inc/std_header.jspf" %>
<%@ include file="/sdsrest/inc/jdbx.jspf" %>
<%@ include file="/sdsrest/inc/json.jspf" %>
<%@ include file="/sdsrest/inc/misc.jspf" %>
<%@ include file="/sdsrest/inc/log.jspf" %>

<c:if test="${empty whoami}"> <c:import url="/whoami.jsp" var="whoami_out" /> </c:if>

<%  Json json = new Json(pageContext);  %>

<%-- 如有错误，捕获到e中 --%>
<c:catch var="e">

    <%
        if ( null==pageContext.getAttribute("payloadJson", PageContext.REQUEST_SCOPE) ) {
            json.getBodyRawJson("payloadText", "payloadJson" );
        }
        json.toMap("${payloadJson}", "jr" );

        new APILog().start( pageContext, (String)pageContext.getAttribute("payloadText", PageContext.REQUEST_SCOPE) ); 

        new Misc(pageContext).assert_Boolean( !"fnd".equalsIgnoreCase((String)pageContext.getAttribute("TABLE_SCHEMA")), "prohibited operation on fnd schema");
        
        Map<String, Object> sqlParam = new LinkedHashMap <>();
        pageContext.setAttribute( "sqlParam", sqlParam );

        Map<String, Object> castSuffix = new LinkedHashMap <>();
        pageContext.setAttribute( "castSuffix", castSuffix );

        Jdbx jdbx = new Jdbx(pageContext); 
    %>

    <%-- get primary key column information --%>  
    <c:set var="sql">
        SELECT STRING_AGG( c.column_name,  ',' order by ordinal_position)  pkey
          FROM information_schema.table_constraints tc 
       -- JOIN information_schema.constraint_column_usage AS ccu USING (constraint_schema, constraint_name)
          JOIN             public.constraint_column_usage AS ccu USING (constraint_schema, constraint_name) 
          JOIN information_schema.columns                 AS c 
            ON c.table_schema = tc.constraint_schema
           AND tc.table_name  = c.table_name 
           AND ccu.column_name = c.column_name
         WHERE tc.constraint_type = 'PRIMARY KEY' 
           AND tc.table_schema = (case when :TABLE_SCHEMA='' then current_schema() else :TABLE_SCHEMA end)
           AND tc.table_name   = :TABLE_NAME	
    </c:set>

    <c:set target="${sqlParam}" property="TABLE_SCHEMA"  value="${TABLE_SCHEMA}" />
    <c:set target="${sqlParam}" property="TABLE_NAME"    value="${TABLE_NAME}" />

    <%-- 执行 SQL --%>
    <%
     jdbx.executeQuery( "${sql}",     "${sqlParam}", "rs",     -1 );
     sqlParam.clear();
    %> 
    
    <c:set var="RETURNING_PKEY" value="${rs.rows[0]['pkey']}" />
    <c:if test="${not empty RETURNING_PKEY}" >
        <c:set var="RETURNING_PKEY" value="RETURNING ${RETURNING_PKEY}" />
    </c:if>

    <%-- get column information --%>
    <c:set var="sql">
        SELECT  COLUMN_NAME, 
                data_type, 
                CASE
                    WHEN COLUMN_NAME ='organization_id' AND data_type = 'uuid'               THEN 'organization_id'
                    WHEN COLUMN_NAME ='created_by'      AND data_type = 'uuid'               THEN 'created_by'
                    WHEN COLUMN_NAME ='updated_by'      AND data_type = 'uuid'               THEN 'updated_by'
                    WHEN c.COLUMN_NAME ='created_by'    AND c.data_type!= 'uuid'             THEN 'created_by_email'
                    WHEN c.COLUMN_NAME ='updated_by'    AND c.data_type!= 'uuid'             THEN 'updated_by_email'   
                    WHEN COLUMN_NAME ='created_at'      AND data_type like 'timestamp%'      THEN 'created_at'
                    WHEN COLUMN_NAME ='updated_at'      AND data_type like 'timestamp%'      THEN 'updated_at'
                END SPECIAL_COLUMN
          FROM  INFORMATION_SCHEMA.COLUMNS
         WHERE  
                table_schema = (case when :TABLE_SCHEMA='' then current_schema() else :TABLE_SCHEMA end)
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

        <c:if test="${fn:contains('uuid,json',r['data_type'])}">
            <c:set target="${castSuffix}" property="${k}"  value="::${r['data_type']}" />
        </c:if>
        
        <c:set var="sp" value="${r['SPECIAL_COLUMN']}" />
        <c:choose>
            <c:when test="${empty sp}" >
                <% /* do nothing for a normal data column */ %>
            </c:when>
            <c:when test="${sp eq 'created_by'}" >
                <c:set target="${sqlParam}" property="${k}"  value="${whoami.user_id}" />
            </c:when>
            <c:when test="${sp eq 'created_by_email'}" >
                <c:set target="${sqlParam}" property="${k}"  value="${whoami.email}" />
            </c:when>
            <%--
            <c:when test="${sp eq 'updated_by'}" >
                <c:set target="${sqlParam}" property="${k}"  value="${whoami.user_id}" />
            </c:when>
            <c:when test="${sp eq 'updated_by_email'}" >
                <c:set target="${sqlParam}" property="${k}"  value="${whoami.email}" />
            </c:when>
            --%>
            <c:when test="${sp eq 'created_at'}" >
                <c:set var="CREATED_AT_COLUMN" value="${k}" />
            </c:when>
            <%--
            <c:when test="${sp eq 'updated_at'}" >
                <c:set var="UPDATED_AT_COLUMN" value="${k}" />
            </c:when>
            --%>
            <c:when test="${sp eq 'organization_id'}" >
                <c:set target="${sqlParam}" property="${k}" value="${whoami.organization_id}" />
            </c:when>
        </c:choose>
    </c:forEach>    

    <%-- build SQL command --%>
    <c:forEach var="c" items="${sqlParam}">
        <c:set var="fields" value="${fields}${(empty fields) ? ' ' : ' , '}${c.key}" />
        <c:set var="values" value="${values}${(empty values) ? ':' : ' ,:'}${c.key}${castSuffix[c.key]}" />
    </c:forEach>

    <c:if test="${not empty CREATED_AT_COLUMN}" >
        <c:set var="fields" value="${fields}${(empty fields) ? ' ' : ' , '}${CREATED_AT_COLUMN}" />
        <c:set var="values" value="${values}${(empty values) ? ':' : ' , '} current_timestamp " />
    </c:if>

<%--
    <c:if test="${not empty UPDATED_AT_COLUMN}" >
        <c:set var="fields" value="${fields}${(empty fields) ? ' ' : ' , '}${UPDATED_AT_COLUMN}" />
        <c:set var="values" value="${values}${(empty values) ? ':' : ' , '} current_timestamp " />
    </c:if>
--%>

    <c:set var="rs" value="${null}" />
    <c:set var="SCHEMA_DOT_TABLE" value="${TABLE_NAME}"></c:set>
    <c:if test="${not empty TABLE_SCHEMA}">
        <c:set var="SCHEMA_DOT_TABLE" value="${TABLE_SCHEMA}.${TABLE_NAME}"></c:set>
    </c:if>
    <c:set var="sql">
        INSERT INTO ${SCHEMA_DOT_TABLE} ( ${fields} ) 
                           VALUES ( ${values} )
                           ${RETURNING_PKEY}
    </c:set>

    <%
        jdbx.execute( "${sql}", "${sqlParam}", "pgReturning" );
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
    json.output( "${param}", "${payloadText}", "${payloadJson}", "${success}", "${sql}",  "${sqlParam}", "${error}", "${rowCount}", "${pgReturning}"  );
%>

<% 
    JSONObject info = new JSONObject();
    info.put("success",     pageContext.getAttribute("success") );
    info.put("pgReturning", pageContext.getAttribute("pgReturning")   );    
    info.put("error",       pageContext.getAttribute("error")   );
    new APILog().append( pageContext, info.toString());

    new APILog().end( pageContext ); 
%>
