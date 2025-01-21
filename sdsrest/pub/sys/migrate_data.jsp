<%@ page language="java" contentType="text/plain; charset=UTF-8" pageEncoding="UTF-8"%>

<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c"%>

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

int check_tomcat_role( final javax.servlet.http.HttpServletRequest request, 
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
                return -1;
            }
        }
    }

    if ( null==request.getUserPrincipal() ){
        return -1;
    };

    if ( !request.isUserInRole("manager-script") ){
        out.println("lack of privilege");
        return -2;
    };

    return 0;
};    



int bash(String cmd, JspWriter out, PageContext p) throws IOException, InterruptedException
{

    // detect OS
    String OS = System.getProperty("os.name").toLowerCase();
    boolean IS_WINDOWS = (OS.indexOf("win") >= 0);

    ProcessBuilder processBuilder = new ProcessBuilder().redirectErrorStream(true);//.inheritIO();
    if (IS_WINDOWS) processBuilder.command("cmd.exe",   "/c", cmd);
    else            processBuilder.command("/bin/bash", "-c", cmd);
    Process start = processBuilder.start();    
    
    // monitor standard error to find out what's wrong
    try ( BufferedReader reader = new BufferedReader(new InputStreamReader(start.getInputStream(), StandardCharsets.UTF_8)) ){
        String line = null;
        while( (line = reader.readLine())!=null ){
            out.println(line);
            out.flush();
        }
    }

    return start.waitFor();
}


Path tempFile( List<String> lines )
{
    Path txtFile = null;
    
    try {
        txtFile = Files.createTempFile(null,null);
        if ( lines!=null ){
            try (BufferedWriter writer = Files.newBufferedWriter(txtFile, StandardCharsets.UTF_8)) {
                for (String line : lines) {
                    writer.append(line);
                    writer.newLine();
                }
            } 
        }
    }
    catch (IOException ex) {
        System.err.println("An IOException was caught: " + ex.getMessage());
        ex.printStackTrace();
    }

    return txtFile.toAbsolutePath();
}
    
    
    
Path mycnf( String username, String password, List<String> otherlines)
{

    List<String> lines = new ArrayList<String>();
    lines.add( "[client]" );
    lines.add( "user=\""     +username + "\"" );
    lines.add( "password=\"" +password + "\"" );

    if ( null!=otherlines) lines.addAll(otherlines);
    
    return tempFile( lines );
}



int mysql_source_sql(PageContext p, String sql_script_file, JspWriter out )
    throws IOException, InterruptedException
{

  String cmd="mysql" + 
    " --defaults-file=" + "\"" + p.getAttribute("mysql_cnf").toString() + "\"" +
    " --host="          + p.getAttribute("mysql_host").toString() +
    " --default-character-set=utf8" +
    " --comments" +
    " --verbose"  + 
    " --ssl-mode=REQUIRED" +
    " --database=" + p.getAttribute("mysql_username").toString() +
    " < " + sql_script_file;

  return bash( cmd , out, p);
}

%>







<c:set var="mysql_host"      value="${initParam.sds_host}" />
<c:set var="mysql_username"  value="${initParam.sds_username}" />
<c:set var="mysql_password"  value="${initParam.sds_password}" />


<%  
    // the current user must have manager-script tomcat role
    if ( check_tomcat_role(request, response, out)!=0 ) return;

    //initialize
    pageContext.setAttribute( "mysql_cnf", mycnf( (String)pageContext.getAttribute("mysql_username"), (String)pageContext.getAttribute("mysql_password"), null) );


    try{
        Path jspPath = Paths.get( application.getRealPath( request.getRequestURI() ) );
        
        String migate_data_sql = Paths.get(jspPath.getParent().toString(), "migrate_data.sql" ).toString();
        out.println("\nexecuting " + migate_data_sql + "\n");
        mysql_source_sql( pageContext, migate_data_sql, out);

        String vhost = (String)pageContext.getAttribute("mysql_username");
        String vhost_migate_data_sql = Paths.get(jspPath.getParent().toString(), vhost+".migrate_data.sql" ).toString();
        if ( Files.exists(Paths.get(vhost_migate_data_sql)) ){
            out.println("\nexecuting " + vhost_migate_data_sql + "\n");
            mysql_source_sql( pageContext, vhost_migate_data_sql, out );
        }
    }catch( Exception e){
        e.printStackTrace();
    }finally{
        Files.deleteIfExists( (Path )pageContext.getAttribute("mysql_cnf") );
    }
%>
