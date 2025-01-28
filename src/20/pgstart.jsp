<%
  request.setCharacterEncoding("utf-8");
  String userid = (String)session.getAttribute( "userid" );
  String language = (String)session.getAttribute( "language" );
  if( language== null || "".equals(language.trim())){
    language="japanese";
    session.setAttribute("language", language);
  }
  Connection con = getConnection(request);
try{
  Statement stmt = con.createStatement();
  //stmt.executeUpdate("SET block_encryption_mode='"+((String)application.getInitParameter("block_encryption_mode"))+"', @rrms_aeskey=unhex('"+(String)application.getInitParameter("rrms_aeskey_hex")+"'), @rrms_initvector=unhex('"+ (String)application.getInitParameter("rrms_initvector_hex") + "')"
    /*, (String)application.getInitParameter("block_encryption_mode")
    , (String)application.getInitParameter("rrms_aeskey_hex")*/
  //);
%>
