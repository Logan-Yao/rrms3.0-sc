<%@ include file="/sdsrest/inc/std_header.jspf" %>
<%@ include file="/sdsrest/inc/json.jspf" %>
<%@ include file="/sdsrest/inc/jdbx.jspf" %>
<%@include file="/sdsrest/inc/jdbxLite.jspf"%>
<%@include file="/sdsrest/inc/log.jspf"%>
<%@include file="/sdsrest/inc/log2.jspf"%>

<c:set var="sql">
    SELECT r.email, r.email_verified,
	       r.id     as user_id,
	       a.organization_id 
      FROM rrms.users  r
      LEFT JOIN app.users a 
        ON a.user_id = r.id
     WHERE r.email = :email
 </c:set>

<% 
    Json json=new Json(pageContext); 
    pageContext.setAttribute( "result" , request.getRemoteUser() );

    Jdbx jdbx=new Jdbx(pageContext);
    jdbx.bHoldConn = true;
 
    try ( java.sql.Connection conn = jdbx.getConnection() ){

        Map<String, Object> sqlParam = new LinkedHashMap <>();
		sqlParam.put( "email",  request.getRemoteUser() );

        javax.servlet.jsp.jstl.sql.Result rs = jdbx.executeQuery((String) pageContext.getAttribute("sql"), sqlParam, -1);

        pageContext.setAttribute("whoami",  (rs.getRowCount() >= 1) ? rs.getRows()[0] : null , PageContext.SESSION_SCOPE );

        java.util.SortedMap whoami = (java.util.SortedMap)pageContext.getAttribute("whoami", PageContext.SESSION_SCOPE );
        
        logAction(
            conn,
            (java.util.UUID)whoami.get("user_id"),
            "materials",
            (java.util.UUID)whoami.get("organization_id"),
            java.util.UUID.fromString("8a785665-d82b-4e98-93a5-48e88e853409"),
            "CREATE",
            null,
            new org.json.JSONObject("{ \"test\":1}"),
            "CREATE test"
        ); 

        logAction(
            conn,
            (java.util.UUID)whoami.get("user_id"),
            "materials",
            (java.util.UUID)whoami.get("organization_id"),
            java.util.UUID.fromString("8a785665-d82b-4e98-93a5-48e88e853409"),
            "DELETE",
            null,
            new org.json.JSONObject("{ \"test\":1}"),
            "CREATE test"
        ); 


        logAction(
            conn,
            (java.util.UUID)whoami.get("user_id"),
            "materials",
            (java.util.UUID)whoami.get("organization_id"),
            java.util.UUID.fromString("8a785665-d82b-4e98-93a5-48e88e853409"),
            "UPDATE",
            new org.json.JSONObject("{ \"name\":1}"),
            null,
            "CREATE test"
        ); 


    }catch (Exception e) {
        e.printStackTrace(); // print stack trace
        pageContext.setAttribute("whoami", null, PageContext.SESSION_SCOPE );
    }

    json.output( "${result}" , "${whoami}" ); 
%>
