<%@ include file="/sdsrest/inc/std_header.jspf" %>

<%
    pageContext.setAttribute("whoami",  null , PageContext.SESSION_SCOPE );

    // javax.servlet.http.HttpServletRequestWrapper.logout
    request.logout();
%>

{
"data": true,
"success": true
}