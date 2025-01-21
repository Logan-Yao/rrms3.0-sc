<%@page import="java.io.*" %>
<%@page import="java.time.format.DateTimeFormatter" %>
<%@page import="java.util.*" %>
<%@page import="javax.servlet.jsp.jstl.sql.*" %>
<%@page import="org.apache.jasper.runtime.PageContextImpl" %>
<%@ page import = "org.json.JSONObject" %>
<%@ page import = "org.json.JSONArray" %>
<%@ page import = "org.json.JSONException" %>


<%!

/*
class JMap extends TreeMap<String, Object> 
{
	JMap( JSONObject json){
		super( String.CASE_INSENSITIVE_ORDER );
		loadJson(json, false);
	}

	JMap( JSONObject json, boolean bConvertToJavaNull ){
		super( String.CASE_INSENSITIVE_ORDER );
		loadJson(json, bConvertToJavaNull);
	}

	public void loadJson(JSONObject json, boolean bConvertToJavaNull)
	{
		this.clear();

		for (String k : json.keySet()) {
			Object v = json.get( k );
			this.put( k, (bConvertToJavaNull && v.equals(JSONObject.NULL)) ? null : v );
		}
	}

	//Determine if the JSONObject contains a specific key.	
	public boolean	has(java.lang.String key)
	{
		return super.containsKey(key);
	}

	//Get the value object associated with a key.
	public java.lang.Object get(java.lang.String key){
		return super.get(key);
	}

	//Get an optional value associated with a key.
	//Parameters:
	//key - A key string.
	//Returns:
	//An object which is the value, or null if there is no value.
	public java.lang.Object opt(java.lang.String key)
	{
		return super.get(key);
	}
}
*/


class Json {


//private	PageContext pageContext = null;



Json( PageContext pageContext ){
	this.pageContext = pageContext;
}

private List<String> debugVariables = Arrays.asList(
				"${param}",
				"${payloadText}",
				"${payloadJson}",
				"${sql}", 
				"${sql1}", "${sql2}", "${sql3}", 
				"${sql4}", "${sql5}", "${sql6}",
				"${sql7}", "${sql8}", "${sql9}",
				"${sqlParam}",
				"${sqlParam1}", "${sqlParam2}", "${sqlParam3}",
				"${sqlParam4}", "${sqlParam5}", "${sqlParam6}",
				"${sqlParam7}", "${sqlParam8}", "${sqlParam9}"
				);

private boolean isDebugVariable(String elName)
{
	return debugVariables.contains( elName );
}


public void output( Map< ?,? > map )
					throws IOException
{
	
	boolean outDebug = Boolean.parseBoolean( pageContext.getServletContext().getInitParameter("output-debug-info-in-json") );

    JSONObject root = this.toJson(map);

	javax.servlet.jsp.JspWriter out = pageContext.getOut();

	if ( outDebug ){
		// With four indent spaces
		out.write( root.toString(4) );
	}else{
		out.write( root.toString() );
	}
}


public void output( String ... elNames)
					throws IOException
{
	
	boolean outDebug = Boolean.parseBoolean( pageContext.getServletContext().getInitParameter("output-debug-info-in-json") );

    JSONObject root = new org.json.JSONObject();
    for (String nm: elNames) {

		Object obj = calcELValue(nm);
		
		if ( isDebugVariable(nm) && !outDebug )	continue;
		
		if ( nm.length()>3 && 
			nm.charAt(0)=='$' &&  nm.charAt(1)=='{' &&  nm.charAt(nm.length()-1)=='}' 
			){
			nm = nm.substring( 2, nm.length()-1 );
		}
		
		root.put(nm, toJsonValue(obj));
	
    }
	
	
	javax.servlet.jsp.JspWriter out = pageContext.getOut();

	if ( outDebug ){
		// With four indent spaces
		out.write( root.toString(4) );
	}else{
		out.write( root.toString() );
	}
}


public Object toJsonValue(Object obj)
{

	if ( null == obj ) {
		return JSONObject.NULL;
	}else if ( obj.equals(JSONObject.NULL) ){
		return obj;
	}else if ( obj instanceof Long     || 
			   obj instanceof Integer  ||
			   obj instanceof Double   ||
			   obj instanceof Float    ||
			   obj instanceof String   ||
			   obj instanceof Boolean ) {
		return obj;
	}else if ( obj instanceof java.sql.Timestamp ) {
		return obj.toString().substring(0,19);	// DATETIME时返回年月日时分秒，不返回毫秒部分	
	}else if ( obj instanceof java.sql.Date ) {
		return obj.toString();					// YYYY-MM-DD
	}else if ( obj instanceof java.time.LocalDateTime ) { // https://dev.mysql.com/doc/relnotes/connector-j/8.0/en/news-8-0-23.html
		return ((java.time.LocalDateTime)obj).format(DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss"));
	}else if ( obj instanceof java.time.LocalDate ) {
		return obj.toString();
	}else if ( obj instanceof org.json.JSONObject ||
			   obj instanceof org.json.JSONArray  ){
		return obj;
	}else if ( obj instanceof javax.servlet.jsp.jstl.sql.Result) {
		return toJson((Result)obj);
	}else if ( obj instanceof java.util.Map< ?,? >  ) {
		return toJson((java.util.Map< ?,? >)obj);
	}else if ( obj instanceof java.util.Collection<?>  ) {
		return new JSONArray((java.util.Collection<?>)obj);
	}else{
		System.out.println( "Encountered unexpected object type in public Object toJsonValue(Object obj)" );
		System.out.println( "Class Name=" + obj.getClass().getName() );
		System.out.println( "toString()=" + obj.toString() );
		return obj.toString();
	}

}



public JSONObject toJson( javax.servlet.jsp.jstl.sql.Result rs )
{
	JSONObject  root = new JSONObject();

	root.put( "isLimitedByMaxRows", rs.isLimitedByMaxRows() );
	root.put( "rowCount", rs.getRowCount() );
//	root.put( "columnNames", rs.getColumnNames() );

	JSONArray  rows = new JSONArray();
	for ( java.util.SortedMap row : rs.getRows() ){
		JSONObject rowJson = new JSONObject();
		for ( String column : rs.getColumnNames() ){
			Object v = row.get(column);
			rowJson.put( column, toJsonValue(v) );
		}
		rows.put( rowJson );
	}
	
	root.put ( "rows", rows );
	
	return root;
}






public JSONObject toJson( Map< ?,? > map )
{
	JSONObject  root = new JSONObject();

    Set< ? > set = map.entrySet();
    Iterator< ? > iterator = set.iterator();
	while (iterator.hasNext()) 
	{
		Map.Entry entry = (Map.Entry)iterator.next();
		Object k = entry.getKey();
		Object v = entry.getValue();
		root.put( k.toString(), toJsonValue(v) );
	}

	return root;
}


public JSONObject decode( String jsonstrEL, String jsonAttr)
	   throws JSONException
{
	
	String jsonStr = (String)calcELValue(jsonstrEL);
	if ( jsonStr==null ){
		throw new NullPointerException("Please check the value of " + jsonstrEL);
	}
	
	JSONObject json = new JSONObject(jsonStr);  

	this.pageContext.setAttribute( jsonAttr, json );

	return json;
}




public Object seek( String jsonEL, String resultAttr, String ... nodeNames)
	   throws JSONException
{
	
	Object json = (JSONObject)calcELValue(jsonEL);
	if ( json==null ){
		throw new NullPointerException("Please check the value of " + jsonEL);
	}
	
    for (String nm : nodeNames) {

		if ( json instanceof JSONObject ){
			json = ((JSONObject)json).get( nm );
		}else if ( json instanceof JSONArray ){
			json = ((JSONArray)json).get( Integer.parseInt(nm) );
		}else{
			json = null;
			break;
		}
	}
	
	this.pageContext.setAttribute( resultAttr, json );

	return json;
}


// Convert JSONObject to TreeMap<String, Object>(String.CASE_INSENSITIVE_ORDER)
// Also, JSONObject.NULL is converted to null
public Map<String, Object> toMap( String jsonEL, String mapAttr)
	   throws JSONException
{
	
	JSONObject json = (JSONObject)calcELValue(jsonEL);
	if ( json==null ){
		throw new NullPointerException("Please check the value of " + jsonEL);
	}



	if ( json instanceof JSONObject ){
		
		Map<String, Object> map = new TreeMap<String, Object>(String.CASE_INSENSITIVE_ORDER);

		for (String k : json.keySet()) {
			Object v = json.get( k );
			if ( !map.containsKey(k) ){
				map.put( k, v.equals(JSONObject.NULL) ? null : v );
			}else{
				throw new IllegalArgumentException("Duplicated key in json data: " + k );
			}
		}

		if ( mapAttr!= null && mapAttr.length()>0 ){	
			this.pageContext.setAttribute( mapAttr, map );
		}

		return map;
	}
	
	return null;

}

/*

public JMap toJMap( String jsonEL, String mapAttr)
	   throws JSONException
{
	
	JSONObject json = (JSONObject)calcELValue(jsonEL);
	if ( json==null ){
		throw new NullPointerException("Please check the value of " + jsonEL);
	}


	if ( json instanceof JSONObject ){
		
		JMap map = new JMap(json, false);
		
		this.pageContext.setAttribute( mapAttr, map );

		return map;
	}
	
	return null;

}

*/


public List<Object> toList( String jsonEL, String listAttr)
	   throws JSONException
{
	
	JSONArray json = (JSONArray)calcELValue(jsonEL);
	if ( json==null ){
		throw new NullPointerException("Please check the value of " + jsonEL);
	}


	if ( json instanceof JSONArray ){
		
		List<Object> list = new ArrayList<Object>();

		for (int i=0; i<json.length(); i++) {
			Object v = json.get( i );
			list.add( i, v.equals(JSONObject.NULL) ? null : v );
		}
		
		this.pageContext.setAttribute( listAttr, list );

		return list;
	}
	
	return null;

}



public JSONObject getBodyRawJson(String bodyRawAttr, String jsonObjectAttr)
	throws JSONException
{
	return (JSONObject) getBodyRawJson2( bodyRawAttr, jsonObjectAttr);
}


public Object getBodyRawJson2(String bodyRawAttr, String jsonObjectAttr)
	throws JSONException
{
	// if request content type is given, it must be application/json
	String contentType = this.pageContext.getRequest().getContentType();
	if ( contentType != null && !contentType.equals("application/json") ){
		throw new UnsupportedOperationException("Request content type :" +contentType + ". application/json is expected.");
	}

	//for reading CJK characaters in posted json 
	if ( this.pageContext.getRequest().getCharacterEncoding()==null ){
		try{
			this.pageContext.getRequest().setCharacterEncoding("UTF-8");
		} catch (Exception e) {
			e.printStackTrace(); // print stack trace
		}
	}
	
	final int BUF_SIZE = 4 * 1024;
	
	StringBuffer strBuffer = new StringBuffer();
	String line = null;

	try ( BufferedReader reader = this.pageContext.getRequest().getReader() ){
		
		char[] buffer = new char[BUF_SIZE];
		int len = 0;

		while ( (len = reader.read(buffer,0,BUF_SIZE))>0 ){
			strBuffer.append(buffer,0,len);
		}
		
	} catch (Exception e) { 
		e.printStackTrace();  // print stack trace 
	}

	String bodyRaw = strBuffer.toString();
	this.pageContext.setAttribute( bodyRawAttr, bodyRaw );
	
	JSONObject jsonObject = null;
	JSONArray  jsonArray  = null;
	JSONException eObject = null;
	JSONException eArray  = null;

	if ( bodyRaw !=null && bodyRaw.length()>0 ){
		try{
			jsonObject = new JSONObject(bodyRaw);
		}catch(JSONException e1){
			eObject = e1;
			try{
				jsonArray = new JSONArray(bodyRaw);
			}catch(JSONException e2){
				eArray = e2;
			}
		}
		if ( eObject!=null && eArray!= null ){
			throw new JSONException( eObject.getMessage() + "\n" + eArray.getMessage() );
		}
	}else{
		jsonObject = new JSONObject();
	}

	Object result =  (jsonObject != null) ? jsonObject : jsonArray ;
	this.pageContext.setAttribute( jsonObjectAttr, result );
	return result;
}


%>
<%@ include file="/sdsrest/inc/common01.jsp" %>
<%!

} //end of class Json

%>
