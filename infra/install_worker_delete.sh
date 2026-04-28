#!/bin/bash
dnf update -y
dnf install -y python3 python3-pip git
cd /home/ec2-user
git clone https://github.com/JuanCamiloDorado/Proyect-IOT.git proyecto
cd proyecto
pip3 install -r requirements.txt
sleep 120
nohup python3 workers/consumer_delete.py > /var/log/worker_delete.log 2>&1 &
