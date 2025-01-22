<%

    // get parameters   
    String TABLE_NAME   = request.getParameter("TABLE_NAME");
    String TABLE_SCHEMA = request.getParameter("TABLE_SCHEMA");

    // null?
    if ( null==TABLE_NAME   ) TABLE_NAME = "";
    if ( null==TABLE_SCHEMA ) TABLE_SCHEMA = "";

    // if TABLE_SCHEMA is not given, find it from TABLE_NAME
    if ( TABLE_SCHEMA.isEmpty() && TABLE_NAME.contains(".") ){
       String[] table_name = TABLE_NAME.split("\\.");
       if ( table_name.length >1 ) {
          TABLE_SCHEMA=table_name[0];
          TABLE_NAME  =table_name[1];
       }
    }

//  stop assigning sds as default
//  if ( TABLE_SCHEMA.isEmpty() ) TABLE_SCHEMA="sds";
    
    pageContext.setAttribute("TABLE_NAME",   TABLE_NAME  );
    pageContext.setAttribute("TABLE_SCHEMA", TABLE_SCHEMA);

%>

