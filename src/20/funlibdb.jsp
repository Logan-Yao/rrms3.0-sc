<%
// last update 2019/7/18
%>
<%!
public Connection getConnection(javax.servlet.ServletRequest request) throws Exception {

  String srv = request.getServerName();   // second
  Object obj = new InitialContext().lookup("java:comp/env/jdbc/"+srv);
  if ( obj != null && obj instanceof javax.sql.DataSource ) {
    return ((javax.sql.DataSource)obj).getConnection();
  }
  
  srv = "default";
  return ((javax.sql.DataSource)new InitialContext().lookup("java:comp/env/jdbc/"+srv)).getConnection();
}
public Connection getConnection(javax.servlet.http.HttpServletRequest request) throws Exception {

  String[] parts = request.getRequestURI().split("/");
  String srv = parts.length>0 ? parts[0] : "";
  if( "".equals(srv) ) srv = request.getServerName();
  Object obj = new InitialContext().lookup("java:comp/env/jdbc/"+srv);
  if ( obj != null && obj instanceof javax.sql.DataSource ) {
    return ((javax.sql.DataSource)obj).getConnection();
  }
  
  srv = "default";
  return ((javax.sql.DataSource)new InitialContext().lookup("java:comp/env/jdbc/"+srv)).getConnection();
}
public Connection getConnection(javax.servlet.http.HttpServletRequest request, HttpSession session) throws Exception {
  return getConnection(request);
}
public Connection getConnection(String dns) throws Exception {
  return ((javax.sql.DataSource)new InitialContext().lookup("java:comp/env/jdbc/"+dns)).getConnection();
}
%>