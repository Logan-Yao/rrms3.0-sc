<%@ include file="/sdsrest/inc/std_header.jsp" %>
<%@ include file="/sdsrest/inc/json.jsp" %>
<%@ include file="/sdsrest/inc/misc.jsp" %>


<%-- 预处理 --%>
<%
    Misc misc = new Misc(pageContext);
    Json json = new Json(pageContext); 
%>


<%-- 如有错误，捕获到e中 --%>
<c:catch var="e">
<%
    //读取来自客户端的 json 数据
    json.getBodyRawJson("payloadText", "payloadJson" );
    JSONObject jr = (JSONObject)pageContext.getAttribute("payloadJson");


    //https://stackoverflow.com/questions/18664579/recommended-way-to-save-uploaded-files-in-a-servlet-application
    final String context_param_name = "sdsrest-pub-file-path";
    String root_path = pageContext.getServletContext().getInitParameter(context_param_name);
    if ( root_path==null || root_path.isEmpty() ){
		throw new IllegalArgumentException(context_param_name + " is not defined or empty in web.xml");        
    }

    File file = new File(root_path);
    if ( !file.exists() ){
		throw new IllegalArgumentException(root_path + " does not exist");        
    }else{
        root_path=file.getCanonicalPath();
    }

    String path = jr.optString("path");
    if ( path!=null && ! path.isEmpty() ) {
        file = new File( file, path );
        if ( !file.exists() ){
            throw new IllegalArgumentException(path + " does not exist");        
        }
    }

    String  name   = jr.optString ("name");
    if ( name==null || name.isEmpty() ){
		throw new IllegalArgumentException("file name is not specified");        
    }

    file = new File( file, name );
    String full_path = file.getCanonicalPath();
    if ( full_path.length()<=root_path.length() || !full_path.startsWith(root_path) ){
        throw new IllegalArgumentException( "invalid path or file name.");        
    }

    boolean append = jr.optBoolean("append");
 
    try (FileOutputStream fos_put = new FileOutputStream( file, append ) )
    {
        String content_base64 = (String)jr.opt("content_base64");
        if ( content_base64 != null && content_base64.length()>0 ){
            byte[] content = Base64.getDecoder().decode(content_base64);
            fos_put.write(content);
        }
    }
%>
</c:catch>

<%-- 依据SQL执行结果设定返回值 success 等 --%>
<c:set var="success"        value="${false}" />
<c:choose>
     <c:when test="${not empty e}">
        <c:set var="errorMessage" value="${e.toString()}" />
        <% 
            Exception e = (Exception)pageContext.getAttribute("e");
            e.printStackTrace(); 
        %>
    </c:when>
    <c:otherwise>
        <c:set var="success"  value="${true}" />
    </c:otherwise>
</c:choose>


<%-- 输出Json结果 --%>
<%
    json.output( "${success}", "${errorMessage}" );
%>
