<%@ include file="/sdsrest/inc/std_header.jspf" %>

<%@ include file="/sdsrest/inc/jdbx.jspf" %>
<%@ include file="/sdsrest/inc/json.jspf" %>
<%@ include file="/sdsrest/inc/misc.jspf" %>
<%@ include file="/sdsrest/inc/digest.jspf" %>


<c:if test="${(empty whoami) or (whoami.JSESSIONIDSSO ne cookie.JSESSIONIDSSO.value)}"> <c:import url="/whoami.jsp" var="whoami_out" /> </c:if>



<%  Json json = new Json(pageContext); %>

<%-- 如有错误，捕获到e中 --%>
<c:catch var="e">
    <%
        pageContext.setAttribute( "userid" , request.getRemoteUser() );

     // new Misc(pageContext).assert_DMLOperation("delete", (String)pageContext.getAttribute("TABLE_SCHEMA"), (String)pageContext.getAttribute("TABLE_NAME") );

        json.getBodyRawJson("payloadText", "payloadJson" );
        json.toMap("${payloadJson}", "jr" );

        Map<String, Object> sqlParam = new LinkedHashMap <>();
        pageContext.setAttribute( "sqlParam", sqlParam );

        Map<String, Object> priColumns = new LinkedHashMap <>();
        pageContext.setAttribute( "priColumns", priColumns );

        Jdbx jdbx = new Jdbx(pageContext); 


        String storedCredential = hashPassword("it#S8Oflbutraya");
        pageContext.setAttribute( "storedCredential", storedCredential );


        Boolean bMatch = matchePassword ( "it#S8Oflbutraya", storedCredential );
        pageContext.setAttribute( "bMatch", bMatch );

    %>

</c:catch>

<%-- 输出Json结果 --%>
<%
    json.output( "${storedCredential}", "${bMatch}" );
%>
