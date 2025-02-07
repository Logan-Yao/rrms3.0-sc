<%@ include file="/sdsrest/inc/std_header.jspf" %>
<%@ include file="/sdsrest/inc/jdbx.jspf" %>
<%@ include file="/sdsrest/inc/json.jspf" %>
<%@ include file="/sdsrest/inc/misc.jspf" %>

<c:if test="${(empty whoami) or (whoami.JSESSIONIDSSO ne cookie.JSESSIONIDSSO.value)}"> <c:import url="/whoami.jsp" var="whoami_out" /> </c:if>

<%  Json json = new Json(pageContext); %>

<%-- 如有错误，捕获到e中 --%>
<c:catch var="e">
    <%
        json.getBodyRawJson("payloadText", "payloadJson" );
        json.toMap("${payloadJson}", "jr" );

        Map<String, Object> sqlParam = new LinkedHashMap <>();
        pageContext.setAttribute( "sqlParam", sqlParam );

        Jdbx jdbx = new Jdbx(pageContext); 
    %>


    <c:set var="sql">
        CALL sdsmgr(:operator, :userid, :id, :id2)
    </c:set>
    <c:set target="${sqlParam}" property="operator"     value="${jr.operator}" />
    <c:set target="${sqlParam}" property="userid"       value="${ not empty sessionScope.userid ? sessionScope.userid : 'whoami?'}" />
    <c:set target="${sqlParam}" property="id"           value="${jr.id}" />
    <c:set target="${sqlParam}" property="id2"          value="${jr.id2}" />

    <%-- 执行 SQL --%>
    <%
     jdbx.executeUpdate( "${sql}", "${sqlParam}", "rowCount");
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
    json.output( "${param}", "${payloadText}", "${payloadJson}", "${success}", "${sql}",  "${sqlParam}", "${errorMessage}" );
%>
