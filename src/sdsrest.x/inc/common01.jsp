<%@ page import="javax.el.*" %>

<%!

private	PageContext pageContext = null;

public Object calcELValue( String elString) 
				throws 	java.lang.NullPointerException,
						PropertyNotFoundException,
						ELException
{
	
    javax.servlet.jsp.PageContext _jspx_page_context = this.pageContext;

	return 
	  new org.apache.jasper.el.JspValueExpression(
				this.getClass().getCanonicalName() + ".calcELValue('" + elString + "')",
				_jsp_getExpressionFactory().createValueExpression(_jspx_page_context.getELContext(), elString, java.lang.Object.class)
		).getValue(_jspx_page_context.getELContext());
}

%>
