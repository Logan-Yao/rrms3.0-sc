<%@ include file="/sdsrest/inc/std_header.jspf" %>
<%@ include file="/sdsrest/inc/json.jspf" %>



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

int bash(String cmd, List<String>stdout, PageContext p) throws IOException, InterruptedException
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
            stdout.add(line);
        }
    }

    return start.waitFor();
}
%>



<%  
    Json json = new Json(pageContext); 
    json.getBodyRawJson("payloadText", "payloadJson" );
    json.toMap("${payloadJson}", "jr" );
    Map<String, Object> jr = (Map<String, Object>)pageContext.getAttribute("jr");

    ArrayList<String> stdout = new ArrayList<String>();
    pageContext.setAttribute( "stdout", stdout);
%>



<%-- 如有错误，捕获到e中 --%>
<c:catch var="e">
<%

    // detect OS
    String OS = System.getProperty("os.name").toLowerCase();
    boolean IS_WINDOWS = (OS.indexOf("win") >= 0);

    String upgrade_sh;
    Path jspPath = Paths.get( application.getRealPath( request.getRequestURI() ) );
    if ( IS_WINDOWS ){
        upgrade_sh = Paths.get(jspPath.getParent().toString(), "deploy.bat").toString();
    }else{
        upgrade_sh = Paths.get(jspPath.getParent().toString(), "deploy.sh" ).toString();
        // chmod u+x upgrade.sh
        File f = new File(upgrade_sh);
        if (!f.canExecute()) f.setExecutable(true,true);
    }


    // 1 virtual host
    String host = request.getParameter("host");
    host =  (null!=host) ? host.trim() : ""; 
    if ( host.length()==0 ) {
        host = request.getServerName();
    }

    // 2 job id
    String jobid = request.getParameter("jobid");
    jobid =  (null!=jobid) ? jobid.trim() : "null"; 


    // 3 GITLAB_PRIVATE_TOKEN
    String  gitlab_private_token = application.getInitParameter("gitlab-private-token");

    // 4, 5 tomcat manager username , password
    String tomcat_manager_username = application.getInitParameter("tomcat-manager-username");
    String tomcat_manager_password = application.getInitParameter("tomcat-manager-password");


    String[] args = new String[]{ host, jobid, gitlab_private_token, tomcat_manager_username, tomcat_manager_password};

    Integer exitcode = bash( upgrade_sh + " " + String.join(" ", args),  stdout, pageContext);

    // mask secret info from log 
    for (int i=0; i<stdout.size(); i++){
        String s = stdout.get(i);
        if ( s.contains(gitlab_private_token) ){
            s = s.replace( gitlab_private_token, "gitlab_private_token" );
            stdout.set(i, s);
        }
        if ( s.contains(tomcat_manager_username) ){
            s = s.replace( tomcat_manager_username, "tomcat_manager_username" );
            stdout.set(i, s);
        }
        if ( s.contains(tomcat_manager_password) ){
            s = s.replace( tomcat_manager_password, "tomcat_manager_password" );
            stdout.set(i, s);
        }
    }

    pageContext.setAttribute( "exitcode", exitcode);
%>
</c:catch>

<c:set var="success"        value="${true}" />

<c:if test="${not empty e}">
    <c:set var="errorMessage" value="${e.toString()}" />
    <% ((Exception)pageContext.getAttribute("e")).printStackTrace(); %>
    <c:set var="success"        value="${false}" />        
</c:if>

<c:if test="${success and exitcode!=0}">
    <c:set var="errorMessage" value="upgrade script completed with exitcode ${exitcode}, please check the message." />
    <c:set var="success"        value="${false}" />        
</c:if>

<% json.output( "${success}", "${errorMessage}", "${stdout}" );  // 输出Json结果 %>

