<%@ page import="java.io.*"%>
<%@ page import="java.net.URL"%>
<%@ page import="java.nio.file.Files"%>
<%@ page import="java.nio.file.Paths"%>
<%@ page import="java.security.MessageDigest" %>
<%@ page import="java.sql.*"%>
<%@ page import="java.text.*"%>
<%@ page import="java.util.*"%>
<%@ page import="java.util.regex.*" %>
<%@ page import="javax.naming.*"%>
<%@ page import="javax.el.*" %>
<%@ page import="javax.servlet.jsp.jstl.sql.*" %>
<%@ page import="com.honeycomb_tr.NamedPreparedStatement" %>

<%--
<%@ page import="org.apache.commons.io.IOUtils" %>
<%@ page import="org.apache.commons.mail.DefaultAuthenticator" %>
<%@ page import="org.apache.commons.mail.EmailException" %>
<%@ page import="org.apache.commons.mail.HtmlEmail" %>
<%@ page import="org.jsoup.Jsoup" %>
<%@ page import="org.jsoup.nodes.*" %>
--%>

<%--
required jar packages:
	commons-email-1.5.jar
	commons-io-2.2.jar
	jsoup-1.8.3.jar
	javax.mail-1.5.6.jar
--%>

<%!

class Misc {

	public void assert_UserTypeId_is(String ... expectedUserTypes)
		 throws java.lang.UnsupportedOperationException
	{

		String UserTypeId = (String)this.pageContext.getSession().getAttribute("usertypeid");

		for (String expectedUserType: expectedUserTypes) {
			if (UserTypeId == null || UserTypeId.length()==0) {
				if ( expectedUserType == null || expectedUserType.length()==0 ){
					return; // matched
				} 
			}else if ( UserTypeId.equals(expectedUserType) )	
			{
				return; // matched
			}
		}

		throw new java.lang.UnsupportedOperationException("To use this functionality, you must be a " + 
		  
		               ( expectedUserTypes.length==1 ? 
		                 expectedUserTypes[0] : 
					     " member of " + Arrays.toString(expectedUserTypes) ) ); 
	}


	public void assert_EL_Exp(String elExpression, String errorMessage )
	{

		Object val = this.calcELValue(elExpression);
		if ( val==null ){
			throw new NullPointerException("EL expression is null. Please check the value of " + elExpression);
		}

		if (val instanceof Boolean){
			assert_Boolean( (Boolean)val, errorMessage );
		}else{
			System.out.println( elExpression );
			System.out.println( val.getClass().getName() );
			throw new UnsupportedOperationException("Unspported Type: " + val.getClass().getName() );
		}
 	}


	public void assert_Boolean(Boolean boolVal, String errorMessage )
	{

		if ( boolVal==null  ||  ! boolVal.booleanValue() ){
			throw new RuntimeException(errorMessage);
		}
 	}


	Misc( PageContext pageContext ){
		this.pageContext = pageContext;
	}

	public void assert_DMLOperation(String dmlOperation, String tableSchema, String tableName)
		 throws java.lang.UnsupportedOperationException
	{

        String schema_dot_table;
        if ( tableSchema != null && !tableSchema.isEmpty() ){ 
            schema_dot_table = tableSchema + "." + tableName;
        }else{
            schema_dot_table = tableName;
        }

        String pname4all = "sdsrest-api-db-table";
        String pname4op  = pname4all + "-" + dmlOperation; 

        String patternstr  = this.pageContext.getServletContext().getInitParameter( pname4op  );
        if ( patternstr == null || patternstr.isEmpty() ){
            patternstr     = this.pageContext.getServletContext().getInitParameter( pname4all );
        }
        if ( patternstr == null || patternstr.isEmpty() ){
            throw new RuntimeException( "InitParameter not defined. Parameter Name: " + pname4all + " or " + pname4op );
        }

        if ( ! Pattern.matches( patternstr, schema_dot_table) ){
            throw new java.lang.UnsupportedOperationException( "Table " + schema_dot_table + " does not exist, or " +dmlOperation + " is not allowed." );             
		}
	}


%>
<%@ include file="/sdsrest/inc/common01.jsp" %>
<%!

} //end of class Misc


%>
