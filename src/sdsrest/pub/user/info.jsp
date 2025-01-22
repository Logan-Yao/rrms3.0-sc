<%@ include file="/sdsrest/inc/std_header.jspf" %>
<%@ include file="/sdsrest/inc/jdbx.jspf" %>
<%@ include file="/sdsrest/inc/misc.jspf" %>

<%
    Map<String, Object> sqlParam = new LinkedHashMap <>();
    pageContext.setAttribute( "sqlParam", sqlParam );

    Jdbx jdbx = new Jdbx(pageContext); 
%>

<c:set var="sql">
    SELECT  user.id,
            ifnull(user.name,'') as name,
            ifnull(userrole.roleId,'')                                             as roleId, 
            (select sdata from hcsys  where id='upload.home')                     as system_sdata,
            (select japanese from vocabulary where id = 'company.name')            as company_name_jp ,
            ifnull(DATABASE(),'')                                                  as src
      FROM user
      LEFT JOIN userrole ON user.id = userrole.userid
     WHERE user.id = :userid
     ORDER  BY userrole.roleid DESC
     LIMIT  1   
</c:set>

<c:set target="${sqlParam}" property="userid"  value="${ not empty sessionScope.userid ? sessionScope.userid : ''}" />

<%
    String returnAttr = request.getParameter("returnAttr");
    if ( null!=returnAttr && 0!=returnAttr.length() ){
        jdbx.executeQuery( "${sql}",     "${sqlParam}", "rs",     -1 );
        request.setAttribute( returnAttr, pageContext.getAttribute("rs"));
    }
%> 

