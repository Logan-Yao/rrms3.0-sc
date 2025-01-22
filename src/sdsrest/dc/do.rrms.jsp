<%@ include file="/sdsrest/inc/std_header.jspf" %>
<%@ include file="/sdsrest/inc/json.jspf" %>
<%  Json json = new Json(pageContext); %>


<%@page import="java.util.*" %>
<%@page import="java.io.*" %>
<%@page import="java.nio.charset.StandardCharsets" %>
<%@page import="java.nio.file.Files" %>
<%@page import="java.nio.file.Path" %>
<%@page import="java.sql.*" %>
<%@page import="javax.servlet.jsp.jstl.sql.*" %>
<%@page import="com.honeycomb_tr.NamedPreparedStatement" %>
<%@page import="com.honeycomb_tr.ResultImpl2" %>
<%@page import="org.apache.taglibs.standard.tag.common.sql.DataSourceWrapper" %>
<%@page import="org.apache.commons.lang3.StringEscapeUtils" %>
<%@page import="org.apache.commons.lang3.StringUtils" %>

<%!

int bash(String cmd, List<String>stdout, PageContext p) throws IOException, InterruptedException
{
    javax.servlet.jsp.JspWriter out = p.getOut();
    // detect OS
    String OS = System.getProperty("os.name").toLowerCase();
    boolean IS_WINDOWS = (OS.indexOf("win") >= 0);
    
    // run command
    ProcessBuilder processBuilder = new ProcessBuilder().redirectErrorStream(true);//.inheritIO();
    if (IS_WINDOWS) processBuilder.command("cmd.exe",   "/c", cmd);
    else            processBuilder.command("/bin/bash", "-c", cmd);
    Process start = processBuilder.start();

    // monitor standard error to find out what's wrong
    try ( BufferedReader reader = new BufferedReader(new InputStreamReader(start.getInputStream(), StandardCharsets.UTF_8)) ){
        String line = null;
        while( (line = reader.readLine())!=null ){
            if (stdout.size()>20) stdout.remove(11);
            stdout.add(StringUtils.substring(line,0,200));
            out.print(" ");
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


int download_dc_table(PageContext p, String dc_db, String dc_table, String local_db, List<String> stdout )
        throws IOException, InterruptedException
{
      String mysqldump = "mysqldump" +
        " --defaults-file=" + "\"" + p.getAttribute("dc_cnf").toString() + "\"" +
        " --host="          + p.getAttribute("dc_host").toString() +
        " --ssl-mode=REQUIRED" +
        " --no-create-db --lock-tables=false --compress --force --verbose" +
    //  " --column-statistics=0" +  // mysqldump 8 against 5.7
        " " + dc_db + " " + dc_table 
        ;

      String mysql="mysql" + 
        " --defaults-file=" + "\"" + p.getAttribute("sds_cnf").toString() + "\"" +
        " --host="          + p.getAttribute("sds_host").toString() +
        " --default-character-set=utf8" +
        " --comments" +
        " --compress" +
        " --verbose"  + 
        " --ssl-mode=REQUIRED" +
        " --database=" + local_db;

      String cmd = mysqldump + " | " + mysql;
      stdout.add( "Download " + dc_table);
      return bash( cmd , stdout, p);
}


javax.servlet.jsp.jstl.sql.Result executeQuery(java.sql.Connection conn, String sql, Map parameters, int maxRows)
    throws SQLException
{

    Map pMap = new HashMap();
    String std_sql = NamedPreparedStatement.replaceBindParams(sql, pMap);

    try(  PreparedStatement ps = conn.prepareStatement(std_sql);
        ResultSet rs = NamedPreparedStatement.executeQuery(ps, pMap, parameters);	){
//		return javax.servlet.jsp.jstl.sql.ResultSupport.toResult(rs, maxRows);
        return new com.honeycomb_tr.ResultImpl2(rs, -1, maxRows);
    }
}


int executeUpdate( java.sql.Connection conn, String sql, Map parameters)
    throws SQLException
{

    Map pMap = new HashMap();
    String std_sql = NamedPreparedStatement.replaceBindParams(sql, pMap);

    try(  PreparedStatement ps = conn.prepareStatement(std_sql) ){
    return NamedPreparedStatement.executeUpdate(ps, pMap, parameters);				
    }
}

void output_spaces(javax.servlet.jsp.JspWriter out)
    throws IOException
{
    //workaround for cloudflare error 524,5xx 
    for(int i=0; i<10*1024; i++) out.print(" ");
    out.println("");
    out.flush();
}
%>


<c:set var="AppName" value="${initParam.dc_appname}" />

<c:set var="dc_host"     value="${initParam.dc_host}" />
<c:set var="dc_username" value="${initParam.dc_username}" />
<c:set var="dc_password" value="${initParam.dc_password}" />
<c:set var="sds_host"     value="${initParam.sds_host}" />
<c:set var="sds_username" value="${initParam.sds_username}" />
<c:set var="sds_password" value="${initParam.sds_password}" />
<c:set var="sds_schema" value="${initParam.sds_schema}" />

<c:set var="success"        value="${true}" />

<sql:setDataSource var="dc_db" driver="com.mysql.jdbc.Driver"
    url="jdbc:mysql://${dc_host}:3306/workshop?useUnicode=yes&characterEncoding=UTF-8&useSSL=true&verifyServerCertificate=false"
    user="${dc_username}" password="${dc_password}" />

<sql:setDataSource var="sds_db" driver="com.mysql.jdbc.Driver"
    url="jdbc:mysql://${sds_host}:3306/workshop?useUnicode=yes&characterEncoding=UTF-8&useSSL=true&verifyServerCertificate=false"
    user="${sds_username}" password="${sds_password}" />


<%
    //workaround for cloudflare error 524,5xx 
    output_spaces(out);

    //initialize
    PageContext p = pageContext;
    p.setAttribute( "dc_cnf",  mycnf( (String)p.getAttribute("dc_username"),  (String)p.getAttribute("dc_password") , null) );
    p.setAttribute( "sds_cnf", mycnf( (String)p.getAttribute("sds_username"), (String)p.getAttribute("sds_password"), null) );

    json.getBodyRawJson("payloadText", "payloadJson" );
    json.toMap("${payloadJson}", "jr" );
    Map<String, Object> jr = (Map<String, Object>)p.getAttribute("jr");

    ArrayList<String> stdout = new ArrayList<String>();
    p.setAttribute( "stdout", stdout);
%>


<c:if test="${param.func eq 'check'}">

    <%-- 如有错误，捕获到e中 --%>
    <c:catch var="e">
        <%
            // Download DC_list_version and RegulatoryList from Data Center
            download_dc_table(p, "dev", "DC_list_version", "workshop", stdout );
            output_spaces(out);
            download_dc_table(p, "dev", "RegulatoryList",  "workshop", stdout );
            output_spaces(out);
            download_dc_table(p, "dev", "principal",       "workshop", stdout );
            output_spaces(out);
        %>
    </c:catch>

     <c:if test="${not empty e}">
        <c:set var="errorMessage" value="${e.toString()}" />
        <% ((Exception)pageContext.getAttribute("e")).printStackTrace(); %>
        <c:set var="success"        value="${false}" />        
    </c:if>

    <% json.output( "${success}", "${errorMessage}", "${stdout}" );  // 输出Json结果 %>
</c:if>


<c:if test="${(param.func eq 'update') and (not empty jr.TableName)}">

    <%  Connection dc_db  = null; %>

    <%-- 如有错误，捕获到e中 --%>
    <c:catch var="e">

        <% 
            dc_db  = ((DataSourceWrapper)p.getAttribute("dc_db")).getConnection();
            executeQuery( dc_db, "select GET_LOCK('workshop.lawcsv', -1)", null, -1 ); 
        %>
        <% output_spaces(out); %>

         <sql:update dataSource="${sds_db}">
            INSERT INTO dc.DC_update_log ( TableName, startedOn) VALUES( ?, NOW() );
            <sql:param value="${jr.TableName}" />
        </sql:update>
        <% output_spaces(out); %>


        <%-- 在数据中心加工数据？ RRMS直接下载--%>

        <%-- 2023-12-15 DC数据异常，DC_list_version中登记了DC_0687_01，但实际上DC_0687_01表本身不存在
             下载之前，删除workshop中同名表 --%>
        <sql:update dataSource="${sds_db}">
             DROP TABLE IF EXISTS workshop.${jr.TableName} 
        </sql:update>

        <%-- 下载 --%>
        <% 
            int exitCode = download_dc_table(p, "dev", (String)jr.get("TableName"), "workshop", stdout );
            if ( exitCode !=0 ) throw new Exception("download_dc_table returns " + exitCode );
        %>
        <% output_spaces(out); %>

        <%-- 下载后，如果该表存在，说明下载成功 --%>
        <sql:query dataSource="${sds_db}" var="rsCount">
            SELECT COUNT(*) FROM workshop.${jr.TableName} 
        </sql:query>

        <%-- 删除本地原有数据Table --%>
        <sql:update dataSource="${sds_db}">
             DROP TABLE IF EXISTS dc.${jr.TableName} 
        </sql:update>
        <% output_spaces(out); %>
        <sql:update dataSource="${sds_db}">
             CREATE TABLE dc.${jr.TableName} like workshop.${jr.TableName}
        </sql:update>
        <% output_spaces(out); %>

        <%-- 插入新数据 --%>
        <sql:update dataSource="${sds_db}">
            INSERT INTO dc.${jr.TableName} select * from workshop.${jr.TableName}
        </sql:update>
        <% output_spaces(out); %>

        <%-- 更新 HCTRegulationList --%>
        <sql:update dataSource="${sds_db}">
         insert into dc.HCTRegulationList_base (id,country,name,nameEN,version,tn,createby,createon,
                       required, code, 
                       negative, comment, `date`, latest, subfn, casfn, active)
                 value (?, # id  DC_0345_02
                        ?, # country US
                        ?, # name TSCA使用禁止または制限対象物質リスト-2017
                        ?, # nameEN
                        substr(?,-2), # version
                        ?, # tn DC_0345_02,
                        'system', # createby
                        sysdate(), # createon
                        ?,  # required 追加 HCTRegulationList.required  获取 DC的 RegulatoryList.required
                        ?,  # code     追加 HCTRegulationList.code  获取 DC的 DC_list_version.Id+RegulatoryList.CountryNId （DC_list_version.Id 去除 DC_ 这三个字符） 例如 0360_01US
                        (case ?                # CMT18980.2796013: negative　数据源：dc的 RegulatoryList.negativeId
                           when 'N' then 'yes' # negativeId = N  则在RRMS 的 HCTRegulationList.negative 输出结果为 yes
                           when 'P' then 'no'  # negativeId = P  则在RRMS 的 HCTRegulationList.negative 输出结果为 no
                           else          null
                          end),
                        ?,      # ②　comment　数据源：dc的 RegulatoryList.Overview
                        ?,      # ③　date　数据源：dc的 DC_list_version.date
                        ?,      # latest
                        'name', # ④　subfn ='name'  
                        'cas' , # ⑤　casfn ='cas'
                        'yes'   # ⑥　active = 'yes'
                      )
               on duplicate key update
                   id     = ?, # id  DC_0345_02
                   country= ?, # country US
                   name   = ?, # name TSCA使用禁止または制限対象物質リスト-2017
                   nameEN = ?, # nameEN
                   version= substr(?,-2), # version
                   tn     = ?, # tn DC_0345_02,
                   UpdateBy= 'system',
                   UpdateOn= sysdate(),
                   required=?,
                   code=?,
                   negative=
                         (case ?                # CMT18980.2796013: negative　数据源：dc的 RegulatoryList.negativeId
                           when 'N' then 'yes' # negativeId = N  则在RRMS 的 HCTRegulationList.negative 输出结果为 yes
                           when 'P' then 'no'  # negativeId = P  则在RRMS 的 HCTRegulationList.negative 输出结果为 no
                           else          null
                          end),
                   comment = ?,     # ②　comment　数据源：dc的 RegulatoryList.Overview
                   `date` = ?,      # ③　date　数据源：dc的 DC_list_version.date
                   latest = ?,      # latest
                   subfn  = 'name', # ④　subfn ='name',
                   casfn  = 'cas' , # ⑤　casfn ='cas'
                   active = 'yes'   # ⑥　active = 'yes'

            <sql:param value = "${jr.TableName}" />
            <sql:param value = "${jr.country}" />
            <sql:param value = "${jr.listName}-${jr.version}" />
            <sql:param value = "${jr.listNameEN}" />
            <sql:param value = "${jr.TableName}" />
            <sql:param value = "${jr.TableName}" />
            <sql:param value = "${jr.required}" />
            <sql:param value = "${jr.code}" />
            <sql:param value = "${jr.negativeId}" />
            <sql:param value = "${jr.Overview}" />
            <sql:param value = "${jr.date}" />
            <sql:param value = "${jr.latest}" />
            
            <sql:param value = "${jr.TableName}" />
            <sql:param value = "${jr.country}" />
            <sql:param value = "${jr.listName}-${jr.version}" />
            <sql:param value = "${jr.listNameEN}" />
            <sql:param value = "${jr.TableName}" />
            <sql:param value = "${jr.TableName}" />
            <sql:param value = "${jr.required}" />
            <sql:param value = "${jr.code}" />
            <sql:param value = "${jr.negativeId}" />
            <sql:param value = "${jr.Overview}" />
            <sql:param value = "${jr.date}" />
            <sql:param value = "${jr.latest}" />
        </sql:update>
        <% output_spaces(out); %>

        <sql:update dataSource="${sds_db}">
          INSERT IGNORE INTO ${sds_schema}.HCTRegulationList 
          SELECT * FROM                 dc.HCTRegulationList
           WHERE ID not in (
              select id from ${sds_schema}.HCTRegulationList
            );
        </sql:update>

        <%-- 更新LOG --%>
        <sql:update dataSource="${sds_db}">
            UPDATE dc.DC_update_log set completedON=now() WHERE TableName=? AND completedON IS NULL
            <sql:param value="${jr.TableName}" />
        </sql:update>
        <% output_spaces(out); %>

        <sql:query dataSource="${sds_db}" var="rs">
            SELECT * FROM dc.DC_update_log WHERE TableName=? ORDER BY startedOn DESC LIMIT 1
            <sql:param value="${jr.TableName}" />
        </sql:query>

    </c:catch>
 
     <c:if test="${not empty e}">
        <c:set var="errorMessage" value="${e.toString()}" />
        <% ((Exception)pageContext.getAttribute("e")).printStackTrace(); %>
        <c:set var="success"        value="${false}" />
    </c:if>

    <% 
        json.output( "${success}", "${errorMessage}", "${stdout}", "${rs}" );  // 输出Json结果 
        dc_db.close();
    %>
</c:if>

<%
    Files.deleteIfExists( (Path )p.getAttribute("dc_cnf") );
    Files.deleteIfExists( (Path )p.getAttribute("sds_cnf") );
%>
