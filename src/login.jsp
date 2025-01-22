<%@ include file="/sdsrest/inc/std_header.jspf" %>

<%-- 

<%@page import="java.util.*" %>
<%@page import="java.io.*" %>
<%@page import="java.nio.charset.StandardCharsets" %>
<%@page import="java.nio.file.Files" %>
<%@page import="java.nio.file.Path" %>
<%@page import="java.nio.file.Paths" %>
<%@page import="java.sql.*" %>
<%@page import="javax.servlet.jsp.jstl.sql.*" %>
<%@page import="com.honeycomb_tr.NamedPreparedStatement" %>
<%@page import="com.honeycomb_tr.ResultImpl2" %>
<%@page import="org.apache.taglibs.standard.tag.common.sql.DataSourceWrapper" %>
<%@page import="org.apache.commons.lang3.StringEscapeUtils" %>



<%!
    // login and privilege check

String tomcat_user_info( final javax.servlet.http.HttpServletRequest request, 
                         final javax.servlet.http.HttpServletResponse response,
                         JspWriter out ) throws IOException
{
    if ( null==request.getUserPrincipal() ){
        final String authorization = request.getHeader("Authorization");
        if (authorization != null && authorization.toLowerCase().startsWith("basic")) {
            // Authorization: Basic base64credentials
            String base64Credentials = authorization.substring("Basic".length()).trim();
            byte[] credDecoded = Base64.getDecoder().decode(base64Credentials);
            String credentials = new String(credDecoded, StandardCharsets.UTF_8);
            // credentials = username:password
            final String[] values = credentials.split(":", 2);
            final String   username = values[0];
            final String   password = values[1];
            try {
                request.login( username, password );
            }catch( ServletException e){
                out.println(e.getMessage());
                return "error";
            }
        }
    }

    if ( null==request.getUserPrincipal() ){
        return "null";
    };
    
    return request.getRemoteUser();


};    


%>


--%>



<jsp:include page="whoami.jsp" />


