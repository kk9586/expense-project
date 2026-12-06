#!/bin/bash



log_folder="/var/log/shell-script"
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

dnf install mysql-server -y
VALIDATE $? "installing mysql-server"

systemctl enable mysqld
VALIDATE $? "enabling mysql-server"

systemctl start mysqld
VALIDATE $? "starting mysql-server"

mysql -h 172.31.31.175 -u root -pExpenseApp@1 -e "show databases;" &>>$log_file
if [ $? -ne 0 ]
   then 
       echo -e " $Y mysql root password is not setup...setting now $N"
       mysql_secure_installation --set-root-pass ExpenseApp@1
    else
       echo -e "mysql root password is already setup...$Y skipping $N" | tee -a $log_file 
    fi    
VALIDATE $? "setting up root password" | tee -a $log_file

