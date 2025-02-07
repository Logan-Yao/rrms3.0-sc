<%@ include file="/sdsrest/inc/std_header.jspf" %>
<%@ include file="/sdsrest/inc/jdbx.jspf" %>
<%@ include file="/sdsrest/inc/json.jspf" %>
<%@ include file="/sdsrest/inc/misc.jspf" %>
<%@ include file="/sdsrest/inc/log.jspf" %>

<c:if test="${(empty whoami) or (whoami.JSESSIONIDSSO ne cookie.JSESSIONIDSSO.value)}"> <c:import url="/whoami.jsp" var="whoami_out" /> </c:if>

<%  
    Json json = new Json(pageContext);  
    Jdbx jdbx = new Jdbx(pageContext); 
    jdbx.bHoldConn = true;
    jdbx.getConnection().setAutoCommit(false);
%>

<%-- 如有错误，捕获到e中 --%>
<c:catch var="e">

    <%
    //  new Misc(pageContext).assert_DMLOperation("merge", (String)pageContext.getAttribute("TABLE_SCHEMA"), (String)pageContext.getAttribute("TABLE_NAME") );

        Object jResult = json.getBodyRawJson2("payloadText", "payloadJson" );

        new APILog().start( pageContext, (String)pageContext.getAttribute("payloadText", PageContext.REQUEST_SCOPE) ); 

        // 此JSP 支持 单一Json Object 或 Json Object数组
        // 如果 请求数据是 Json Object数组，直接使用。
        // 如果 请求数据是 单一Json Object，创建 一个 payloadJsonList， 将Json Object放入其中

        if ( jResult instanceof JSONArray ){
            json.toList( "${payloadJson}", "payloadJsonList" );
        }else{
            List<Object> payloadJsonList = new ArrayList<Object>();
            payloadJsonList.add(0, jResult);
            pageContext.setAttribute( "payloadJsonList", payloadJsonList ); 
        }
        pageContext.setAttribute( "payloadJson", null );    // erase payloadJson


        List<Object> pgReturningList = new ArrayList<Object>();
        pageContext.setAttribute( "pgReturningList", pgReturningList ); 
    %>


    <c:forEach items="${payloadJsonList}" var="payloadJson">
        
        <%  json.toMap("${payloadJson}", "jr" ); 

            Map<String, Object> sqlParam = new LinkedHashMap <>();
            pageContext.setAttribute( "sqlParam", sqlParam );

            Map<String, Object> castSuffix = new LinkedHashMap <>();
            pageContext.setAttribute( "castSuffix", castSuffix );

            Map<String, Object> insColumns = new LinkedHashMap <>();
            pageContext.setAttribute( "insColumns", insColumns );

            Map<String, Object> priColumns = new LinkedHashMap <>();
            pageContext.setAttribute( "priColumns", priColumns );

            Map<String, Object> updColumns = new LinkedHashMap <>();
            pageContext.setAttribute( "updColumns", updColumns );
        %>


        <%-- get column information --%>
        <c:set var="sql">
            SELECT c.COLUMN_NAME, 
            c.data_type,
            CASE
                WHEN c.COLUMN_NAME ='organization_id' AND c.data_type = 'uuid'               THEN 'organization_id'
                WHEN c.COLUMN_NAME ='created_by'      AND c.data_type = 'uuid'               THEN 'created_by'
                WHEN c.COLUMN_NAME ='updated_by'      AND c.data_type = 'uuid'               THEN 'updated_by'
                WHEN c.COLUMN_NAME ='created_by'      AND c.data_type!= 'uuid'               THEN 'created_by_email'
                WHEN c.COLUMN_NAME ='updated_by'      AND c.data_type!= 'uuid'               THEN 'updated_by_email'   
                WHEN c.COLUMN_NAME ='created_at'      AND c.data_type like 'timestamp%'      THEN 'created_at'
                WHEN c.COLUMN_NAME ='updated_at'      AND c.data_type like 'timestamp%'      THEN 'updated_at'
            END SPECIAL_COLUMN,
            pk.primary_key
            FROM  information_schema.columns   c
            LEFT JOIN
            (
                SELECT c.column_name,  'Y' as primary_key
                FROM information_schema.table_constraints tc 
            -- JOIN information_schema.constraint_column_usage AS ccu USING (constraint_schema, constraint_name) 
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
            ORDER BY c.ordinal_position;
        </c:set>

        <c:set target="${sqlParam}" property="TABLE_SCHEMA"  value="${TABLE_SCHEMA}" />
        <c:set target="${sqlParam}" property="TABLE_NAME"    value="${TABLE_NAME}" />

        <%-- 执行 SQL --%>
        <%
        jdbx.executeQuery( "${sql}",     "${sqlParam}", "rs",     -1 );
        sqlParam.clear();
        %> 

        <%-- 如果 请求数据包含此数据 --%>
        <c:forEach items="${rs.rows}" var="r">
            <c:set var="k" value="${r['COLUMN_NAME']}" />
            <c:if test="${jr.containsKey(k)}" >
                <c:set target="${insColumns}" property="${k}"  value="" />
                <c:if test="${'Y' ne r['PRIMARY_KEY']}" >
                    <c:set target="${updColumns}" property="${k}"  value="" />
                </c:if>
                <c:set target="${sqlParam}"   property="${k}"  value="${[ jr.get(k) ]}" />
            </c:if>
        </c:forEach>

         <%-- 下面与 请求数据是否包含此数据 无关--%>
         <c:forEach items="${rs.rows}" var="r">
            <c:set var="k" value="${r['COLUMN_NAME']}" />

            <%-- data_type --%>
            <c:if test="${fn:contains('uuid,json',r['data_type'])}">  <%-- 如果 字段类型是 uuid,json, 在SQL语句中 需要类型转换 ::uuid ::json --%>
                <c:set target="${castSuffix}" property="${k}"  value="::${r['data_type']}" />
            </c:if>

            <%-- SPECIAL_COLUMN --%>
            <c:set var="sp" value="${r['SPECIAL_COLUMN']}" />
            <c:choose>
                <c:when test="${sp eq 'created_by'}" >
                    <c:set target="${insColumns}" property="${k}"  value="" />                  
                    <c:set target="${sqlParam}"   property="${k}"  value="${whoami.user_id}" />
                </c:when>
                <c:when test="${sp eq 'created_by_email'}" >
                    <c:set target="${insColumns}" property="${k}"  value="" />     
                    <c:set target="${sqlParam}"   property="${k}"  value="${whoami.email}" />
                </c:when>
                <c:when test="${sp eq 'updated_by'}" >
                    <c:set target="${updColumns}" property="${k}"  value="" />     
                    <c:set target="${sqlParam}"   property="${k}"  value="${whoami.user_id}" />
                </c:when>
                <c:when test="${sp eq 'updated_by_email'}" >
                    <c:set target="${updColumns}" property="${k}"  value="" />
                    <c:set target="${sqlParam}"   property="${k}"  value="${whoami.email}" />
                </c:when>
                <c:when test="${sp eq 'created_at'}" >
                    <c:set target="${insColumns}" property="${k}"  value="NOW()" />
                </c:when>
                <c:when test="${sp eq 'updated_at'}" >
                    <c:set target="${updColumns}" property="${k}"  value="NOW()" />
                </c:when>

                <c:when test="${(sp eq 'organization_id')  and   ('Y' ne r['PRIMARY_KEY'])   and  (not jr.containsKey(k)) }" >
                    <c:set target="${insColumns}" property="${k}"  value="" />    
                    <c:set target="${updColumns}" property="${k}"  value="" />
                    <c:set target="${sqlParam}" property="${k}" value="${whoami.organization_id}" />
                </c:when>
            </c:choose>
            
            <%-- PRIMARY_KEY --%>
            <c:choose>
                <c:when test="${'Y' eq r['PRIMARY_KEY']}" >
                    <c:set target="${priColumns}" property="${k}"  value="${k}" />
                </c:when>
            </c:choose>
            
        </c:forEach>    

        <%-- build SQL command --%>
        <c:set var="insFields" value="" />
        <c:set var="insValues" value="" />
        <c:set var="setClause" value="" />
        <c:set var="whereClause" value="" />

        <%-- for insert --%>
        <c:forEach var="c" items="${insColumns}">
            <c:set var="insFields" value="${insFields}${(empty insFields) ? ' ' : ' , '}${c.key}" />
            <c:choose>
                <c:when test="${empty c.value}">
                    <c:set var="insValues" value="${insValues}${(empty insValues) ? ':' : ' ,:'}${c.key}${castSuffix[c.key]}" />
                </c:when>
                <c:otherwise>
                    <c:set var="insValues" value="${insValues}${(empty insValues) ? ':' : ' , '}${c.value}" />
                 </c:otherwise>
            </c:choose>
        </c:forEach>



        <%-- for update --%>
        <c:forEach var="c" items="${priColumns}">
            <c:set var="whereClause" value="${whereClause} ${(empty whereClause) ? ' ' : ' AND '}${c.key} = :${c.key}${castSuffix[c.key]}" />
            <c:set var="conClause"   value="${conClause} ${(empty conClause)   ? '' : ',  '}${c.key}" />
        </c:forEach>
        <c:forEach var="c" items="${updColumns}">
            <c:choose>
                <c:when test="${empty c.value}">
                    <c:set var="setClause"   value="${setClause}   ${(empty setClause)   ? ' ' : '  ,  '}${c.key} = :${c.key}${castSuffix[c.key]}" />
                </c:when>
                <c:otherwise>
                    <c:set var="setClause"   value="${setClause}   ${(empty setClause)   ? ' ' : '  ,  '}${c.key} = ${c.value}" />
                 </c:otherwise>
            </c:choose>
        </c:forEach>

        <c:set var="rs" value="${null}" />
        <c:set var="SCHEMA_DOT_TABLE" value="${TABLE_NAME}"></c:set>
        <c:if test="${not empty TABLE_SCHEMA}">
            <c:set var="SCHEMA_DOT_TABLE" value="${TABLE_SCHEMA}.${TABLE_NAME}"></c:set>
        </c:if>

        <c:set var="sql">
            UPDATE ${SCHEMA_DOT_TABLE}    
            SET ${setClause}    
            WHERE  ${whereClause}
            RETURNING ${conClause}    
        </c:set>

        <%
            jdbx.execute( "${sql}", "${sqlParam}", "pgReturning" );
            pgReturningList.add( pageContext.getAttribute("pgReturning") ); 
        %>

    </c:forEach>  <%-- payloadJsonList --%>


    <%
        // 如果 请求数据是 Json Object数组，pgReturning = pgReturningList
        if ( jResult instanceof JSONArray ) pageContext.setAttribute("pgReturning", pageContext.getAttribute("pgReturningList") );
    %>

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
    json.output( "${param}", "${payloadText}", "${payloadJson}", "${success}", "${sql}",  "${sqlParam}", "${error}", "${pgReturning}"  );
%>


<% 
    JSONObject info = new JSONObject();
    info.put("success",     pageContext.getAttribute("success") );
    info.put("pgReturning", pageContext.getAttribute("pgReturning")   );    
    info.put("error",       pageContext.getAttribute("error")   );
    new APILog().append( pageContext, info.toString());

    new APILog().end( pageContext ); 
%>