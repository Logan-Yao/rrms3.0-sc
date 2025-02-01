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
    //  new Misc(pageContext).assert_DMLOperation("merge", (String)pageContext.getAttribute("TABLE_SCHEMA"), (String)pageContext.getAttribute("TABLE_NAME") );

        Object jResult = json.getBodyRawJson2("payloadText", "payloadJson" );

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
            
            <%-- 
                Primary Columns 
                System Controled Updatable Columns : UPDATEON, UPDATEBY, 
                Usual Updatable Columns
            --%>
            <c:choose>
                <c:when test="${'Y' eq r['PRIMARY_KEY']}" >
                    <c:set target="${priColumns}" property="${k}"  value="${k}" />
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
            <c:set var="values" value="${values}${(empty values) ? ':' : ' ,:'}${c.key}${castSuffix[c.key]}" />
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
        <c:forEach var="c" items="${priColumns}">
            <c:set var="conClause"   value="${conClause} ${(empty conClause)   ? '' : ',  '}${c.key}" />
        </c:forEach>
        <c:forEach var="c" items="${updColumns}">
            <c:set var="setClause"   value="${setClause}   ${(empty setClause)   ? ' ' : '  ,  '}${c.key} = :${c.key}${castSuffix[c.key]}" />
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
            INSERT INTO ${SCHEMA_DOT_TABLE} ( ${fields} )    VALUES ( ${values} )    
            ON CONFLICT ( ${conClause} )    DO UPDATE SET ${setClause}    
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

