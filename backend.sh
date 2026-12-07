#!/bin/bash


log_folder="/var/log/backend"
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

dnf module list nodejs
VALIDATE $? "listing nodejs versions"

dnf module disable nodejs -y &>>$log_file
VALIDATE $? "disable default nodejs"

dnf module enable nodejs:26 -y &>>$log_file
VALIDATE $? "enable nodejs:24"

dnf install nodejs -y &>>$log_file
VALIDATE $? "installing nodejs"

id expense 
if [ $? -ne 0 ]
   then 
       echo -e "expense user is not exists.. $G creating $N"
       useradd expense &>>$log_file
       VALIDATE $? "creating expense user"
else
      echo -e "expense user is already exists...$Y skipping $N"
fi

mkdir -p /app       #it will create the app folder
VALIDATE $? "creating /app folder"

curl -o /tmp/backend.zip https://expense-builds.s3.us-east-1.amazonaws.com/expense-backend-v2.zip
VALIDATE $? "downloading backend application code"

cd /app
rm -rf /app/*     #remove the existing code
unzip /tmp/backend.zip
VALIDATE $? "extracting the backend application code"

npm install

cp /home/ec2-user/expense-project/backend.service  /etc/systemd/system/backend.service
#here we have created backend.service file and copied and pasted to systemd location, here we can
#access vim due to we are running a script , only humans can access vim editor manually.

#before we start the backend service , we have download the mysql and connect to database server 
#otherwise we get connection errors.

#load the data before running

#dnf install mysql -y 
#VALIDATE $? "installing mysql client"

#mysql -h 172.31.16.220 -uroot -pExpenseApp@1 < /app/schema/backend.sql
#VALIDATE $? "schema loading"

#now we can start the backend service

systemctl daemon-reload
VALIDATE $? "daemon-reload"

systemctl enable backend
VALIDATE $? "enable backend" 

systemctl start backend
VALIDATE $? "start backend"

dnf install mysql -y 
VALIDATE $? "installing mysql client"

mysql -h 172.31.23.102 -uroot -pExpenseApp@1 < /app/schema/backend.sql
VALIDATE $? "schema loading"

systemctl restart backend
VALIDATE $? "restart backend"







