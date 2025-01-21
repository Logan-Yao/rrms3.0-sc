<%@ include file="/sdsrest/inc/std_header.jsp" %>
<%@ include file="/sdsrest/inc/jdbx.jsp" %>
<%@ include file="/sdsrest/inc/json.jsp" %>
<%@ include file="/sdsrest/inc/misc.jsp" %>

<%
    Json json = new Json(pageContext);

    Map<String, Object> sqlParam = new LinkedHashMap <>();
    pageContext.setAttribute( "sqlParam", sqlParam );

    Jdbx jdbx = new Jdbx(pageContext, "chat"); // 此jsp访问测试环境的shared数据库schema，需要使用名称为"jdbc/chat"的数据库连接池
%>


<c:set var="sql">
    INSERT  INTO shared.chatuser ( id,  name,  src,  company,  admin, UpdateOn  )
                          VALUES (:id, :name, :src, :company, :admin, sysdate() )
    ON DUPLICATE KEY UPDATE
            name     = :name,
            src      = :src,
            company  = :company,
            admin    = ( case when :system_sdata='prod' then :admin      # 生产环境，更新
                              else admin                                 # 非生产环境，保持现有 admin
                         end ),
            UpdateOn = sysdate()

</c:set>


<c:catch var="e">

    <% new Misc(pageContext).assert_EL_Exp("${ not empty sessionScope.userid }", "please login first."); %>

    <c:import var="temp" url="/sdsrest/pub/user/info.jsp">
        <c:param name="returnAttr" value="rs" />
    </c:import>

    <c:forEach items="${rs.rows}" var="r">
        <c:set target="${sqlParam}" property="id"        value="${r.id}" />
        <c:set target="${sqlParam}" property="name"      value="${r.name}" />
        <c:set target="${sqlParam}" property="company"   value="${r.company_name_jp}" />
        <c:set target="${sqlParam}" property="system_sdata"   value="${r.system_sdata}" />
        <c:set target="${sqlParam}" property="admin"     value="${ fn:containsIgnoreCase(r.roleId, 'admin') ? 'admin' : '' }" />
        <c:set target="${sqlParam}" property="src"       value="${r.src}" />
        <%  jdbx.executeUpdate( "${sql}", "${sqlParam}", "rowCount" ); %>
    </c:forEach>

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
    json.output( "${success}", "${errorMessage}", "${rs}", "${sqlParam}" );
%>
