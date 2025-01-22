#!/bin/bash
pushd ../src/
warfile=../war/chat.war
rm   -f  $warfile
jar  -cf $warfile *
curl -T  $warfile    "http://localhost:8080/manager/text/deploy?path=/chat&update=true"  -u tomcat:tomcat
popd
