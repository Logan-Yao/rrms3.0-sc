<%@ include file="/sdsrest/inc/std_header.jspf" %>
<%@ include file="/sdsrest/inc/json.jspf" %>
<%@ include file="/sdsrest/inc/jdbx.jspf" %>
<%@include file="/sdsrest/inc/jdbxLite.jspf"%>
<%@include file="/sdsrest/inc/log.jspf"%>

<c:set var="sql">
    SELECT r.email, r.email_verified,
	       r.id     as user_id,
	       a.organization_id ,
		   a.display_name , 
		   o.name as company_name ,
           public.is_HC(a.organization_id) as isHC
      FROM rrms.users  r
      LEFT JOIN app.users a 
        ON a.user_id = r.id
	  Left JOIN app.organizations o
	  	ON o.id = a.organization_id
     WHERE r.email = :email
 </c:set>

  <c:set var="JSESSIONIDSSO"  value="${cookie.JSESSIONIDSSO.value}" />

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
        
    }catch (Exception e) {
        e.printStackTrace(); // print stack trace
        pageContext.setAttribute("whoami", null, PageContext.SESSION_SCOPE );
    }

    json.output( "${result}" , "${whoami}" ); 

    java.util.SortedMap whoami = (java.util.SortedMap)pageContext.getAttribute("whoami", PageContext.SESSION_SCOPE );
    if ( null != whoami) {
        whoami.put( "JSESSIONIDSSO", pageContext.getAttribute("JSESSIONIDSSO") );
    }

%>
