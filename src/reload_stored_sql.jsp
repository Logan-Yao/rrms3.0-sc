<%@ include file="/sdsrest/inc/std_header.jspf" %>
<%@ include file="/sdsrest/inc/stored_sql_xml.jspf" %>
<%@ include file="/sdsrest/inc/json.jspf" %>


<% 
    application.setAttribute( "global_stored_sql" , new Stored_SQL_XML(pageContext).load() );

    Json json=new Json(pageContext);
    json.output( "${global_stored_sql}" ); 
%>

