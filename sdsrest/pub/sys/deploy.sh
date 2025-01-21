#!/bin/bash

# upgrade www.hcrrms.com 5459139454
VHOST=$1
JOB_ID=$2

#       Type: Personal Access Tokens
# Token name: hcrrms/sys/upgrade
#     Scopes: read_api
PRIVATE_TOKEN=$3
TOMCATUSER=$4
TOMCATUSER_PASSWORD=$5

if [ -z "${VHOST}" ]; then
  echo "HOST is required"
  exit 255
fi

if [ -z "${JOB_ID}" ]; then
  echo "JOB_ID is required"
  exit 255
fi

# The proect id of hcrrms on gitlab.com
PROJECT_ID=40061727


WARFILE=/tmp/hcrrms.${PROJECT_ID}.${JOB_ID}.hcrrms.war
rm -f  ${WARFILE}


echo "downloading artifacts"
CURL_OPTIONS="--silent --show-error --fail --max-time 60 --location"
curl --header "PRIVATE-TOKEN: ${PRIVATE_TOKEN}" "http://172.26.6.191/artifacts/${PROJECT_ID}/${JOB_ID}/hcrrms.war" ${CURL_OPTIONS} --output ${WARFILE}
exitcode=$?
if [ ${exitcode} -ne 0 ]; then
  exit ${exitcode} 
fi
ls -l ${WARFILE}


echo "delply hcrrms.war to ${VHOST}"
CI_ENVIRONMENT_URL=http://localhost:8080
curl -u ${TOMCATUSER}:${TOMCATUSER_PASSWORD} -T ${WARFILE}  --header "Host: ${VHOST}" "$CI_ENVIRONMENT_URL/manager/text/deploy?path=/&update=true" ${CURL_OPTIONS}
exitcode=$?
if [ ${exitcode} -ne 0 ]; then
  exit ${exitcode} 
fi

echo "verify changelog.jsp"
curl --header "Host: ${VHOST}" "$CI_ENVIRONMENT_URL/changelog.jsp" $TOMCAT_OPTIONS
exitcode=$?
if [ ${exitcode} -ne 0 ]; then
  exit ${exitcode} 
fi

echo "execute migrate_data.jsp"
curl -u ${TOMCATUSER}:${TOMCATUSER_PASSWORD} --header "Host: ${VHOST}" "$CI_ENVIRONMENT_URL/migrate_data.jsp" $TOMCAT_OPTIONS
exitcode=$?
if [ ${exitcode} -ne 0 ]; then
  exit ${exitcode} 
fi

rm -f  ${WARFILE}
