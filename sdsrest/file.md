# 文件操作 API

## put 文件上传

文件上传

```http
POST {{MYAPP}}/pub/file/put.jsp
content-type: application/json

{
    "name": "test.txt",
    "content_base64": "YmFzZTY0IHRlc3Q"
}
```

说明:

* name: 服务器端文件名称，生成于/usr/share/tomcat8/webapps/ROOT/sds/files目录下。名称重复的话会覆盖原有文件。
* content_base64: Base64编码的文件内容。
* 调用前请将文件按照Base64方式编码。例如"base64 test"的编码结果为"YmFzZTY0IHRlc3Q"。
* 上面的例子成功执行后，会在sds/files目录下生成文件test.txt，内容为"base64 test"。

返回结果例：

```json
{
  "success": true,
  "errorMessage": null
}
```

* success: 本次调用是否成功，true/false。
* errorMessage: 调用失败时的捕获的错误。
