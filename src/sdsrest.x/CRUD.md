# SDS Common CRUD APIs

## 共通

提供面向SDS数据库以下表的基本CRUD操作。

* ~~accident~~
* comp
* country
* disposal
* ecology
* emtreat
* exposure
* firefight
* firstaid
* handling
* hazard
* ingred
* label
* lawinfo
* others
* phychem
* prod
* section
* sidebar
* stability
* toxity
* transport
* 临时表 (名称以tmp开头的表)
* rawtext
* multilang
不包含基于业务逻辑的数据验证。

Update/Select/Delete时请提供主键。

每次调用操作一条记录。

与通常的数据库客户端同样，结果success=true只表明执行过程中没有捕获程序错误。例如Update时，如果指定主键在表中不存在，Update SQL本身正常结束，没有任何错误，success为true; 同时rowCount=0，表示没有任何数据被更新。如有需要，请检查结果中rowCount或rs.rowCount的数值。

json内的字段名**大小写非敏感**，以方便前端向后端传递数据。

## Create - Insert

```http
POST {{MYAPP}}/pub/db/insert.jsp?TABLE_NAME=comp
```

```json
{
    "ID": "id0001",
    "name":"ABC",
    "tel":"+1-123-456-7890"
}
```

说明:

* TABLE_NAME: 操作对象表名
* json参数: 字段名称，和该字段的内容
* json参数名 与 操作对象表的字段 同名。
* 请传递需要insert的字段即可，非insert对象可以省略。
* createBy，createOn，updateBy，updateOn 自动设定。

返回结果例：

```json
{
  "success": true,
  "LAST_INSERT_ID": null,
  "sqlParam": {
    "createBy": "insert user",
    "updateBy": "insert user",
    "name": "[ABC]",
    "tel": "[+1-123-456-7890]",
    "id": "[id0001]"
  },
  "errorMessage": null,
  "rowCount": 1,
  "sql": "INSERT INTO comp (  id , name , tel , createBy , updateBy , createOn , updateOn ) \r\n                           VALUES ( :id ,:name ,:tel ,:createBy ,:updateBy ,  SYSDATE()  ,  SYSDATE()  )"
}
```

## Read - Select

```http
POST {{MYAPP}}/pub/db/select.jsp?TABLE_NAME=comp
```

```json
{
    "id": "id0001"
}
```

说明:

* TABLE_NAME: 操作对象表名
* json参数: PRIMARY KEY字段名称，和该字段的内容
* json参数名 与 操作对象表的字段 同名。

返回结果例：

```json
{
  "rs": {
    "isLimitedByMaxRows": false,
    "rowCount": 1,
    "rows": [
      {
        "country": "",
        "pcode": "",
        "dept": "",
        "localemtel": "",
        "emtel": "",
        "createBy": "insert user",
        "localemtelID": "",
        "updateBy": "update user",
        "name": "ABC Inc.",
        "tel": "+1-123-456-7890",
        "comment": "",
        "createOn": "2020-01-19 02:16:39.0",
        "id": "id0001",
        "addr": "NY, USA",
        "fax": "",
        "updateOn": "2020-01-19 02:26:32.0",
        "email": ""
      }
    ]
  },
  "success": true,
  "sqlParam": {
    "id": "[id0001]"
  },
  "errorMessage": null,
  "sql": "SELECT * \r\n          FROM comp \r\n         WHERE   id = :id"
}
```

## Update

```http
POST {{MYAPP}}/pub/db/update.jsp?TABLE_NAME=comp
```

```json
{
    "id": "id0001",
    "name":"ABC Inc.",
    "addr":"NY, USA",
    "commnet":""
}
```

说明:

* TABLE_NAME: 操作对象表名
* json参数: 字段名称，和该字段的内容
* json参数名 与 操作对象表的字段 同名。
* 请传递PRIMARY KEY和需要update的字段即可，非update对象可以省略。
* PRIMARY KEY用于定位将被更新的记录。
* updateBy，updateOn 自动设定。

返回结果例：

```json
{
  "success": true,
  "sqlParam": {
    "updateBy": "update user",
    "name": "[ABC Inc.]",
    "id": "[id0001]",
    "addr": "[NY, USA]"
  },
  "errorMessage": null,
  "rowCount": 1,
  "sql": "UPDATE comp \r\n           SET     name = :name     ,  addr = :addr     ,  updateBy = :updateBy     ,  updateOn = SYSDATE()  \r\n         WHERE   id = :id"
}
```

## Merge

Insert和Update的组合。

如果主键尚未存在，插入一条记录，rowCount返回值为1

如果主键已经存在，更新现有记录，rowCount返回值为2来区别插入的情况，实际更新记录数为1。

```http
POST {{MYAPP}}/pub/db/merge.jsp?TABLE_NAME=comp
```

```json
{
    "ID": "id0001",
    "name":"123 Inc.",
    "addr":"123 NY, USA",
    "commnet":""
}
```

说明:

* TABLE_NAME: 操作对象表名
* json参数: 字段名称，和该字段的内容
* json参数名 与 操作对象表的字段 同名。
* PRIMARY KEY用于定位将被更新的记录。
* createBy，createOn，updateBy，updateOn 自动设定。

返回结果例：

```json
{
  "success": true,
  "LAST_INSERT_ID": null,
  "errorMessage": null,
  "rowCount": 2,
  "sql": "INSERT INTO comp (  id , name , addr , createBy , updateBy , createOn , updateOn ) \r\n                           VALUES ( :id ,:name ,:addr ,:createBy ,:updateBy ,  SYSDATE()  ,  SYSDATE()  )\r\n\t\tON DUPLICATE KEY UPDATE\t    name = :name     ,  addr = :addr     ,  updateBy = :updateBy     ,  updateOn = SYSDATE()"
```
----

2021-04-12 改进了merge.jsp 且反应到devsds.honeycomb-tr.com服务器，请使用. 

例如向comp表插入（如ID已经存在的话则更新）3条记录
```
POST {{MYAPP}}/pub/db/merge.jsp?TABLE_NAME=comp
content-type: application/json

[
    {
        "ID": "id0002",
        "name": "123 Inc.",
        "addr": "123 NY, USA",
        "commnet": "2"
    },
    {
        "ID": "id0003",
        "name": "333 Inc.",
        "addr": "333 NY, USA",
        "commnet": "3"
    },
    {
        "ID": "id0004",
        "name": "444 Inc.",
        "addr": "444 NY, USA"
    }
]
```

注意，在记录减少时（例如成分由原来的4个减少到3个），即使使用原来的主键值，多余的记录由于不是更新对象，不会变化。所以在实际使用时，可能需要先调用 stored_sql 执行一条delete语句（sqlType=DELETE）



loop_stored_sql.jsp必须为每个表写SQL，而且是固定参数，

数据按纵向/列排列，例如，上面的数据调用loop_stored_sql.jsp的话，需要将数据重新组织，变成下面的样子

```json
    {
        "ID": ["id0002"，"id0003"，"id0004"],
        "name": ["123 Inc.","333 Inc.","444 Inc."]
         ...
    }
```

## Delete

```http
POST {{MYAPP}}/pub/db/delete.jsp?TABLE_NAME=comp
```

```json
{
    "id": "id0001"
}
```

说明:

* TABLE_NAME: 操作对象表名
* json参数: PRIMARY KEY字段名称，和该字段的内容
* json参数名 与 操作对象表的字段 同名。

返回结果例：

```json
{
  "success": true,
  "sqlParam": {
    "id": "[id0001]"
  },
  "errorMessage": null,
  "rowCount": 1,
  "sql": "DELETE FROM comp \r\n         WHERE   id = :id"
}
```
