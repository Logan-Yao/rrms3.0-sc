#!/bin/bash

echo "<%@page contentType=\"application/json\" pageEncoding=\"UTF-8\"%>"

git log -n 20 --pretty=format:"%h %ad" --date=iso | 
build_date="`TZ="Asia/Tokyo" date +"%Y-%m-%d %T %z"`" \
jq --raw-input --slurp 'split("\n") | 
{
    build_date:       env.build_date,
    log:.    
}'

