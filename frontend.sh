#!/bin/bash

log_folder="/var/log/database"
script_name=$(echo $0 | cut -d "." -f1)
time_stamp=$(date +%Y-%m-%d-%H-%M-%S)
log_file="$log_folder/$script_name-$time_stamp.log"
mkdir -p $log_folder




USERID=$(id -u)
#echo "user id is $USERID"

R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"


CHECK_ROOT(){
if [ $USERID -ne 0 ]
   then
       echo "please run as root previleges"| tee -a $log_file
       exit 1
fi
}



VALIDATE(){

    if [ $1 -ne 0 ]
       then 
           echo -e "$2 is $R failed...$N please check" | tee -a $log_file
        else
           echo -e "$2 is...$G success $N" | tee -a $log_file
    fi          
}

echo "script started executing at $(date)" | tee -a $log_file

CHECK_ROOT

dnf install nginx -y 
VALIDATE $? "install nginx"

systemctl enable nginx
VALIDATE $? "enable nginx"

systemctl start nginx
VALIDATE $? "start nginx"

rm -rf /usr/share/nginx/html/*    #Remove the default content that web server is serving.
VALIDATE $? "removed default content in nginx-server"

curl -o /tmp/frontend.zip https://expense-builds.s3.us-east-1.amazonaws.com/expense-frontend-v2.zip
#downloading the application to temp folder

cd /usr/share/nginx/html         #Extract the frontend content here.where we removed default content.
unzip /tmp/frontend.zip

cp /home/ec2-user/expense-project/frontend.service /etc/nginx/default.d/expense.conf
#here we are placing costume configuration into default.d folder to connect to backend server.

systemctl restart nginx      #Restart Nginx Service to load the changes of the configuration.
VALIDATE $? "restart nginx"



