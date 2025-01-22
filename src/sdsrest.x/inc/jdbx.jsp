<%@page import="java.math.BigInteger" %>
<%@page import="java.sql.*"%>
<%@page import="java.text.*"%>
<%@page import="java.util.*"%>
<%@page import="javax.naming.*"%>
<%@page import="javax.sql.*" %>
<%@page import="javax.servlet.jsp.jstl.sql.*" %>
<%@page import="com.honeycomb_tr.NamedPreparedStatement" %>
<%@page import="com.honeycomb_tr.ResultImpl2" %>

<%!

class JdbCore 
{

    JdbCore( String dbResourceName )
    {
        this.dbResourceName = dbResourceName;
    }


    JdbCore()
    {
        // this.dbResourceName = "jdbc/mysqlsds";	//default dabase resource name
    }


	public void finalize() throws Throwable
	{
		closeConnection();
	}


    String dbResourceName;    //<Resource name="jdbc/mysql634"
 
    java.sql.Connection conn = null;


	/**
	* 创建数据库连接
	* 注意： 请务必在使用后关闭连接
	*/
    public Connection getConnection() 
    		throws NamingException, SQLException  
    {
        if ( null != conn && !conn.isClosed() ) return conn;

        if ( null==dbResourceName || 0==dbResourceName.length() ){
            throw new NullPointerException("Rescource name is empty.");
        }

        Context envContext  = (Context)new InitialContext().lookup("java:comp/env");  // or java:/comp/env
        javax.sql.DataSource ds = (javax.sql.DataSource)envContext.lookup(dbResourceName);
        this.conn =  ds.getConnection();

		this.nulloutUserVariables();

        return this.conn;
    }

	public void closeConnection()
	{
		try{
			if ( null != this.conn && !conn.isClosed() ) {
				this.conn.close();
			}
		}catch(Exception e){
			// e.printStackTrace();
		}finally{
			this.conn=null;
		}
	}



	/**
	null out all user variables
	*/
	private void nulloutUserVariables() 
			throws SQLException  
	{

		if (conn == null)
			return;

		String sql ="SELECT uv.variable_name \n" +
			        "  FROM performance_schema.user_variables_by_thread uv, \n" +
				    "       performance_schema.threads t \n" +
			        " WHERE t.PROCESSLIST_ID =connection_id() \n" +
			        "   AND t.thread_id = uv.thread_id \n" +
					"   AND uv.variable_value IS NOT NULL \n";

		try {
			Result rs = this.executeQuery( sql, null, -1 );
			for( java.util.SortedMap rMap : rs.getRows() ){
				sql = "SET @`" + (String)rMap.get("variable_name") + "`:=NULL";
			//	System.out.println(sql);
				this.executeUpdate( sql, null );
			}
		}catch(Exception e){
			e.printStackTrace();
		}

	}    




	public javax.servlet.jsp.jstl.sql.Result executeQuery(String sql, Map parameters, int maxRows)
			throws SQLException
	{

		Map pMap = new HashMap();
		String std_sql = NamedPreparedStatement.replaceBindParams(sql, pMap);
		
		try(  PreparedStatement ps = conn.prepareStatement(std_sql);
			ResultSet rs = NamedPreparedStatement.executeQuery(ps, pMap, parameters);	){
//			return javax.servlet.jsp.jstl.sql.ResultSupport.toResult(rs, maxRows);
			return new com.honeycomb_tr.ResultImpl2(rs, -1, maxRows);
		}
	}


	public int executeUpdate( String sql, Map parameters)
			throws SQLException
	{

		Map pMap = new HashMap();
		String std_sql = NamedPreparedStatement.replaceBindParams(sql, pMap);
		
		try(  PreparedStatement ps = conn.prepareStatement(std_sql) ){
			return NamedPreparedStatement.executeUpdate(ps, pMap, parameters);				
		}
	}






	/*
	*/
	public int executeInsert(String sqlInsert, Map parameters, List<Long> last_insert_id)
			throws NamingException, SQLException
	{

		int rowCount =  this.executeUpdate( sqlInsert, parameters );

		final String sqlLastID = "SELECT LAST_INSERT_ID()";
		Result rs = this.executeQuery(sqlLastID, null, -1);

		if ( null != last_insert_id ){
			if ( !last_insert_id.isEmpty() ) last_insert_id.clear();
			last_insert_id.add( ((java.math.BigInteger)rs.getRowsByIndex()[0][0]).longValue() );
		}
	
		return rowCount;
	}




	public Map toKVMap( javax.servlet.jsp.jstl.sql.Result rs, String keyColumn )
	{

		if ( rs==null ){
			return null;
		}

		Map  root = new HashMap();

		for ( java.util.SortedMap row : rs.getRows() ){
			HashMap rec = new LinkedHashMap();
			Object key = null;
			for ( String column : rs.getColumnNames() ){
				Object val = row.get(column);
				if ( keyColumn.equalsIgnoreCase(column) ){
					key = val;
				}else{
					rec.put( column, val );
				}
			}

			if ( key != null ) {
				root.put( key, rec );
			}
		}

		return root;
	}


}



class Jdbx extends JdbCore{


	Jdbx( PageContext pageContext ){
		this.pageContext = pageContext;
  
               HttpServletRequest request = (HttpServletRequest) pageContext.getRequest();
               String srv = request.getServerName();
               this.dbResourceName="jdbc/"+srv;

	}

	Jdbx( PageContext pageContext, String dbResourceName ){
		super( (null!=dbResourceName && !dbResourceName.isEmpty() && !dbResourceName.startsWith("jdbc/")) ? dbResourceName="jdbc/"+dbResourceName : dbResourceName);
		this.pageContext = pageContext;
	}

	public boolean bHoldConn = false;

	public void executeQuery( String sqlSelectEL, String parametersEL, String resultAttr, int maxRows )
			throws NamingException, SQLException
	{
		String sql =  (String)this.calcELValue(sqlSelectEL);
		if ( sql==null ){
			throw new NullPointerException("The SQL Statement is null. Please check the value of " + sqlSelectEL);
		}

		Map parameters = null;
		if ( parametersEL != null && parametersEL.length() >0 ){
			parameters = (Map)this.calcELValue(parametersEL);
			if ( parameters==null ){
				throw new NullPointerException("The parameter map is null. Please check the value of " + parametersEL);
			}
		}

		java.sql.Connection conn = super.getConnection();
		try {
			Result rs = super.executeQuery( sql, parameters, maxRows );
			this.pageContext.setAttribute( resultAttr, rs );			
		}finally{
			if ( !this.bHoldConn ) super.closeConnection();
		}
	}




	public void executeUpdate( String sqlUpdateEL, String parametersEL, String rowCountAttr )
			throws NamingException, SQLException
	{
		String sql =  (String)this.calcELValue(sqlUpdateEL);
		if ( sql==null ){
			throw new NullPointerException("The SQL Statement is null. Please check the value of " + sqlUpdateEL);
		}

		Map parameters = null;
		if ( parametersEL != null && parametersEL.length() >0 ){
			parameters = (Map)this.calcELValue(parametersEL);
			if ( parameters==null ){
				throw new NullPointerException("The parameter map is null. Please check the value of " + parametersEL);
			}
		}

		java.sql.Connection conn = super.getConnection();
		try{
			int rowCount = rowCount = super.executeUpdate( sql, parameters );
			this.pageContext.setAttribute( rowCountAttr, new Integer(rowCount) );
		}finally{
			if ( !this.bHoldConn ) super.closeConnection();
		}
	}


	public void executeInsert(
			String sqlInsertEL, 
			String parametersEL, 
			String rowCountAttr, 
			String LAST_INSERT_ID_Attr)
			throws NamingException, SQLException
	{
		String sql = (String)this.calcELValue(sqlInsertEL);
		if ( sql==null ){
			throw new NullPointerException("The SQL Statement is null. Please check the value of " + sqlInsertEL);
		}

		Map parameters = null;
		if ( parametersEL != null && parametersEL.length() >0 ){
			parameters = (Map)this.calcELValue(parametersEL);
			if ( parameters==null ){
				throw new NullPointerException("The parameter map is null. Please check the value of " + parametersEL);
			}
		}


		java.sql.Connection conn = super.getConnection();
		try {

			java.util.ArrayList<Long> last_insert_id = new java.util.ArrayList<>();
			int rowCount =  super.executeInsert( sql, parameters,  last_insert_id);

			if ( rowCountAttr != null && rowCountAttr.length()>0 ){
				this.pageContext.setAttribute( rowCountAttr, new Integer(rowCount) );
			}

			if ( LAST_INSERT_ID_Attr != null && LAST_INSERT_ID_Attr.length()>0 ){
				this.pageContext.setAttribute( LAST_INSERT_ID_Attr, last_insert_id.get(0) );
			}
		}finally{
			if ( !this.bHoldConn ) super.closeConnection();
		}		
		
}





%>
<%@ include file="/sdsrest/inc/common01.jsp" %>
<%!

} //end of class Jdbx

%>
