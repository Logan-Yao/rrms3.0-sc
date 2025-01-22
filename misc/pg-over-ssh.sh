#!/bin/bash

# please setup ~/.ssh/config

#rrms2-vm1-dev
sshHost=18.177.93.193
#In mainland China, please try 443 if ssh fails on port 22. 
#Besides 22, 443 is open too for ssh on 18.177.93.193 
sshPort=22

# rrms-pg-1
pgHost=172.26.9.222


ssh $sshHost -p $sshPort  -L 127.0.0.1:5432:$pgHost:5432
