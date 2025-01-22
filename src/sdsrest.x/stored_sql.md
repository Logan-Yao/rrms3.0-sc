# Stored SQL

## Execute Stored SQL with no parameters

执行指定的预定义SQL命令

```http
POST {{MYAPP}}/pub/db/stored_sql.jsp?SQL_ID=select.prod
```

说明:

预定义ＳＥＬＥＣＴ存储在数据库stored_sql表中，请通过SQL_ID参数指定需要执行的SQL

返回结果例：

```json
{
  "payloadJson": "{}",
  "rs": {
    "isLimitedByMaxRows": false,
    "rowCount": 1,
    "rows": [
      {
        "createBy": "",
        "compid": "0001",
        "updateBy": "",
        "name": "HONEYCOM静态test",
        "nameCN": "甲醛溶液",
        "comment": "",
        "createOn": "2020-01-27 15:52:02.0",
        "id": "0001",
        "ingredid": "0001",
        "nameEN": "Formaldehyde solution",
        "updateOn": null,
        "useas": "用于染料、防腐剂、硬化剂"
      }
    ]
  },
  "param": {
    "SQL_ID": "select.prod"
  },
  "success": true,
  "payloadText": "",
  "sqlParam": {},
  "errorMessage": null,
  "sql": "select * from prod order by id"
}
```

## Execute Stored SQL with parameters

执行含有参数的预定义SQL命令

在sys_dml表中定义查询语句时，请使用冒号声明参数。参数名称应该符合常用编程语言变量名称规范，首字母不可以使用数字等特殊字符。
例如在下面的语句中，**:keyword**表示此处使用一个名称为keyword的参数，在执行时会有具体数值传递进来。

```sql
SELECT * FROM GHScode where class like CONCAT('%' , :keyword , '%') order by id
```

参数的个数没有限制。

调用时，请以json格式提供所需各参数的数值，例如

```http
POST {{MYAPP}}/pub/db/stored_sql.jsp?SQL_ID=select.GHScode.by.keyword
content-type: application/json

{
    "keyword": "致癌"
}
```

## Execute Stored SQL with parameter array

```http
POST {{MYAPP}}/pub/db/loop_stored_sql.jsp?SQL_ID=loop.select.multilang
content-type: application/json

{
    "raw":"EN",
    "rawarr": ["a", "b","c"],
    "target": "ZHs"
}
```

注意： **loop_stored_sql.jsp** 而非 stored_sql.jsp 才能对数组循环查找，结果一次性返回。

返回结果例：

```json
{
  "rs": {
    "isLimitedByMaxRows": false,
    "rowCount": 3,
    "rows": [
      {
        "code": "P4_0001",
        "rawarr": "a",
        "target": "蒸气会强烈刺激呼吸道，且可能引起肺水肿、哮喘。"
      },
      {
        "code": "P4_0002",
        "rawarr": "b",
        "target": "给吸入新鲜空气，根据症状求医/就诊。"
      },
      {
        "code": null,
        "rawarr": "c",
        "target": null
      }
    ]
  },
  "success": true,
  "errorMessage": null
}
```

