export WEBSERVER_BASE_DIR=/home/docent/repo/webserver
export VOLUMES_BASE_DIR=/home/docent/repo/volumes

# cp  $WEBSERVER_BASE_DIR/ini/php.ini /etc/php


sudo apt update
sudo apt-get install -y libldap2-dev apache2
sudo apt install -y  php libapache2-mod-php php-cli php-common php-ldap php-mysql php-xdebug php-xml
sudo apt-get install libldap2-dev
sudo a2enmod rewrite headers

sudo cp webserver/50-xdebug.ini /etc/php/8.5/apache2/conf.d
sudo cp $WEBSERVER_BASE_DIR/conf/*.conf /etc/apache2/sites-available
sudo chown root:root /etc/apache2/sites-available/*.conf

# Disable default site and enable our own
sudo a2dissite 000-default default-ssl
sudo rm /etc/apache2/sites-available/000-default.conf  /etc/apache2/sites-available/default-ssl.conf
sudo a2ensite grades.conf sharepoint.conf admin.conf marketing.conf hrm.conf portal.conf
sudo a2enmod ldap authnz_ldap

sudo cp -r $VOLUMES_BASE_DIR/src/websites/* /var/www/
sudo chown -R www-data:users /var/www/

sudo service apache2 restart

