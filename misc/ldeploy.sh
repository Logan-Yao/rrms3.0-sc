#!/bin/bash
pushd ../src/
warfile=../war/sc.war
rm   -f  $warfile
jar  -cf $warfile *
curl -T  $warfile    "http://localhost:8080/manager/text/deploy?path=/sc&update=true"  -u tomcat:tomcat
popd
