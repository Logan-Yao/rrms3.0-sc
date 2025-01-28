<%
  request.setCharacterEncoding("utf-8");
  
  Map<String,Object> whoami = (Map<String,Object>)pageContext.getAttribute("whoami", PageContext.SESSION_SCOPE);
  String userid = (String)whoami.get("email").toString();
  System.out.println("userid=" + userid);

  String language = (String)session.getAttribute( "language" );
  if( language== null || "".equals(language.trim())){
    language="japanese";
    session.setAttribute("language", language);
  }

  Jdbx jdbx=new Jdbx(pageContext);
  jdbx.bHoldConn = true;

  try ( java.sql.Connection con = jdbx.getConnection() ){
    Statement stmt = con.createStatement();
 %>
