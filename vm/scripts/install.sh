#!/bin/bash
set -e

if [  ! -d /app ]; then
  sudo mkdir /app
fi

sudo chown docent:docent /app
sudo chmod u+rwX /app

echo "-------------------------------------------------------------------------------------------------"
echo "Setting up hosts file"
echo "-------------------------------------------------------------------------------------------------"


echo "127.0.0.1 iam-example-hrm-server identityserver iam-example-hrm-server iam-example-identity-server iam-example-db-server" | sudo tee -a /etc/hosts
echo "127.0.0.1    grades.rbac.docker sharepoint.rbac.docker admin.rbac.docker marketing.rbac.docker hrm.rbac.docker portal.rbac.docker" | sudo tee -a /etc/hosts

echo "-------------------------------------------------------------------------------------------------"
echo "Creating variables"
echo "-------------------------------------------------------------------------------------------------"

export IDENTITY_SERVER_ROOT=/home/docent/repo/identity-server
export IAM_DATABASE_SERVER_ROOT=/home/docent/repo/dbserver
export HRM_DATABASE_SERVER_ROOT=/home/docent/repo/hrm

echo "-------------------------------------------------------------------------------------------------"
echo "Installing new software and setting timezone"
echo "-------------------------------------------------------------------------------------------------"

sudo apt update && sudo apt install -y debconf-utils python3 python3-venv python3-pip tzdata locales mariadb-server
sudo ln -fs /usr/share/zoneinfo/Europe/Amsterdam /etc/localtime
sudo dpkg-reconfigure -f noninteractive tzdata
echo "nl_NL.UTF-8 UTF-8" | sudo tee /etc/locale.gen
sudo locale-gen
sudo update-locale LANG=nl_NL.UTF-8 LC_ALL=nl_NL.UTF-8

# -----------------------------------------------------------
# Make sure the database is accessible from the outside
# CHange the listening device to 0.0.0.0 (all NICs)
# -----------------------------------------------------------

echo "-------------------------------------------------------------------------------------------------"
echo "Changing Mariadb configuration for external access"
echo "-------------------------------------------------------------------------------------------------"

sudo sed -i 's/^[[:space:]]*bind-address[[:space:]]*=[[:space:]]*127\.0\.0\.1/bind-address = 0.0.0.0/' /etc/mysql/mariadb.conf.d/50-server.cnf
sudo service mariadb restart

# -----------------------------------------------------------
#
# Create and seed the database.
#
# -----------------------------------------------------------

echo "-------------------------------------------------------------------------------------------------"
echo "Running Mariadb seeding scripts for IAM and HRM database"
echo "-------------------------------------------------------------------------------------------------"

sudo mariadb < $IAM_DATABASE_SERVER_ROOT/CreateDatabase-and-seed.sql
sudo mariadb < $HRM_DATABASE_SERVER_ROOT/CreateDatabase-and-seed.sql

# Now you can login from your workstation with a Database Management GUI (Like DBEaver, HeidiSQL etc)
# Use the IP-address of the machine and then user = student, password = test1234 . make sure to use the MariaDB driver.

# -----------------------------------------------------------
# Configure the LDAP
# -----------------------------------------------------------

echo "-------------------------------------------------------------------------------------------------"
echo "Configure the LDAP daemon"
echo "-------------------------------------------------------------------------------------------------"

# first set options. then install ldap and restart
cp $IDENTITY_SERVER_ROOT/*.sh /app
cp $IDENTITY_SERVER_ROOT/*.py /app
chmod a+x /app/*.sh /app/*.py

sudo /app/configure_ldap.sh

# set rights

export DEBIAN_FRONTEND=noninteractive
sudo apt-get install -y slapd ldap-utils
sudo mkdir -p /run/slapd
sudo chown openldap:openldap /run/slapd
sudo chmod 755 /run/slapd
sudo service slapd restart

# -----------------------------------------------------------
# Install the ldif files
# -----------------------------------------------------------

echo "-------------------------------------------------------------------------------------------------"
echo "Install the ldif-files in the LDAP service"
echo "-------------------------------------------------------------------------------------------------"

python3 -m venv /app/venv
/app/venv/bin/pip install --upgrade pip
/app/venv/bin/pip install mysql-connector-python ldap3

cp $IDENTITY_SERVER_ROOT/ldif/Ldap-data-*.ldif /app
cp $IDENTITY_SERVER_ROOT/ldif-base/*.base /app

echo "-------------------------------------------------------------------------------------------------"
echo "Copy avatars and upload to the LDAP-entries"
echo "-------------------------------------------------------------------------------------------------"

mkdir /app/avatars

# Create avatar files to container
cp $IDENTITY_SERVER_ROOT/avatars/*.jpeg /app/avatars

# Now load all the entries into the LDAP-identity server
echo "-------------------------------------------------------------------------------------------------"
echo "Now upload all the information to the LDAP: avatars and fake info. Also copy to HRM database"
echo "-------------------------------------------------------------------------------------------------"

/app/slapd-load-entries.sh

