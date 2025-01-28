<%
//20220816 encode error message
//20210811 add most comment parameter a
boolean pgend_www = false;
if( request.getServerName().contains("www.honeycomb") ){ bSkyLog = false; pgend_www = true;}
if( bSkyLog){
  try{
    stmt.executeUpdate("insert into skyaccesslog(jsp,URL,ip,referer, useragent,CreateBy,CreateOn) values ('"
    +request.getRequestURI()+"','"
    +dbEncodeS( request.getRequestURL()+"?"+request.getQueryString()+"&a="+request.getParameter("a") )+"','"
    + getIPAddr(request)+"','"
    +request.getHeader("referer")+"','"
    +dbEncodeS(request.getHeader("User-Agent"))+"','"
    +(String)session.getAttribute("userid")
    +"',now())" );
  } catch( Exception pgende){}
} else if(pgend_www){
  try{
    stmt.executeUpdate("insert into accesslog(jsp,URL,ip,referer, useragent,CreateBy,CreateOn) values ('"
    +request.getRequestURI()+"','"
    +dbEncodeS( request.getRequestURL()+"?"+request.getQueryString()+"&a="+request.getParameter("a") )+"','"
    + getIPAddr(request)+"','"
    +request.getHeader("referer")+"','"
    +dbEncodeS(request.getHeader("User-Agent"))+"','"
    +(String)session.getAttribute("userid")
    +"',now())" );
  } catch( Exception pgende){}
}
}catch(Exception e){
  String ename = e.getClass().getName();
  out.println( (e.getMessage()));
  if( ename.contains("jdbc") ){
    PreparedStatement pgend_ps = con.prepareStatement("insert into rrmslog.errors(requestServerName,requestURI,sqlStatement,errorMessage, errorDate, loginUser) values(?,?,?,?,now(),?)");
    pgend_ps.setString(1, request.getServerName());
    pgend_ps.setString(2, request.getRequestURI()+"?"+request.getQueryString() );
    pgend_ps.setString(3, ""+session.getAttribute("sql"));
    pgend_ps.setString(4, e.getMessage() );
    pgend_ps.setString(5, userid);
    pgend_ps.executeUpdate();
  }
}finally{
  if( con != null ) con.close();
}
%>
<%!
boolean bSkyLog = true;
public Connection getPgConnection(String dns) throws Exception {
  return getConnection(dns);
  //return ((javax.sql.DataSource)new InitialContext().lookup("java:comp/env/jdbc/"+dns)).getConnection();
}
public Connection getPgConnection(javax.servlet.ServletRequest request) throws Exception {
  return getConnection(request);
  //String dns = request.getServerName();   // second
  //return ((javax.sql.DataSource)new InitialContext().lookup("java:comp/env/jdbc/"+dns)).getConnection();
}

%>
