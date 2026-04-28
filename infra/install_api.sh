#!/bin/bash
dnf update -y
dnf install -y python3 python3-pip git
cd /home/ec2-user
git clone https://github.com/JuanCamiloDorado/Proyect-IOT.git proyecto
cd proyecto
pip3 install -r requirements.txt
sleep 90
nohup uvicorn api.main:app --host 0.0.0.0 --port 8000 > /var/log/api.log 2>&1 &
