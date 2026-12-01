# Installatie van alle componenten op 1 Virtuele Machine met Xubuntu Minimal v26.04

## Setup Virtual Box

Download het image voor Xubuntu Minimal, bijvoorbeeld ten tijde van dit schrijven is dat versie 26.04. Maak een nieuwe
machine aan en gebruik een handmatige installatie procedure. Gebruik de gedownloade image
([.ISO]https://xubuntu.org/release/26.04/).

## Installatie - account aanmaken

Maak tijdens installatie 1 docent account

* username = docent
* wachtwoord = docent
* naam van de computer = rbac

![Install-01.png](screendumps/Install-01.png)


## Installatie - tijdzone

Zorg dat de juiste tijdzone geselecteerd is.

![install-02.png](screendumps/install-02.png)

## Installatie - schijven

![install-03.png](screendumps/install-03.png)

## Installatie - bestanden kopieeren

![install-04.png](screendumps/install-04.png)


# Installeren van software

Eerst moeten we de packages upgraden die tussen de release van het image en de huidige datum bijgewerkt zijn

```bash
sudo apt update && sudo apt upgrade
```


## Installatie SSH

Installeer de open SSH client. 

```bash
sudo apt install openssh-server
```


Zorg daarna dat je via de configuratie van je VM-engine verbinding kunt maken met SSH en login als docent:

![config-02-ip-addr.png](screendumps/config-02-ip-addr.png)

## Verbinding maken

Vraag het IP-adres op via `ip addr` en zoek de juiste adapter (in dit geval enop0s8) die een daadwerkelijk adres
van je router heeft gekregen. Let op: dit werkt soms niet op een zakelijke/school omgeving. Gebruik dan een Host-only
adapter.

```bash
 ~/> ip addr
```

![config-01-network-vm.png](screendumps/config-01-network-vm.png)

Open een `cmd` of `powershell` en type

```text
 c:\> ssh docent@192.168.123.41
```

Accepteer de sleutel met 'yes' en geef het wachtwoord 'docent'.

## Installeren SAMBA voor bestanden delen

```bash
sudo apt install samba
```

Configureer Samba. 

```bash
sudo nano /etc/samba
```

En verander de sectie zoals hieronder aangegeven door vooral de ';' weg te halen (deze fungeren als commentaar).

```text
#======================= Share Definitions =======================

# Un-comment the following (and tweak the other settings below to suit)
# to enable the default home directory shares. This will share each
# user's home directory as \\server\username
[homes]
   comment = Home Directories
   browseable = yes

# By default, the home directories are exported read-only. Change the
# next parameter to 'no' if you want to be able to write to them.
   read only = no 

# File creation mask is set to 0700 for security reasons. If you want to
# create files with group=rw permissions, set next parameter to 0775.
;   create mask = 0700

# Directory creation mask is set to 0700 for security reasons. If you want to
# create dirs. with group=rw permissions, set next parameter to 0775.
;   directory mask = 0700

# By default, \\server\username shares can be connected to by anyone
# with access to the samba server.
# Un-comment the following parameter to make sure that only "username"
# can connect to \\server\username
# This might need tweaking when using external authentication schemes
 valid users = %S


```

Concreet:

* [homes]
  * comment = Home Directories
  * browseable = yes
  *  read only = no 
  * valid users = %S


Herstart de samba service en voeg een wachtwoord toe voor de docent. Het is handig om dat wachtwoord te noteren.... 

```bash
sudo service smbd restart
sudo smbpasswd -a docent
New SMB password:
Retype new SMB password:
Added user docent.

```

Ga nu naar de bestandsverkenner op jouw eigen werkplek (Windows Verkenner, Finder, Nautilus etc) en zoek het netwerk
af naar het IP-adres van de machine (bijv. 192.168.123.41 in mijn geval).

Maak een netwerkverbinding. Bijvoorbeeld op Windows via de netwerk verkenner. Gebruik de gegevens zoals in de afbeelding.

![config-03-samba-connect-linux.png](screendumps/config-03-samba-connect-linux.png)

# Bestanden overzetten

Nu we bestanden kunnen delen met de virtuele machine kunnen we ook de configuratie bestanden uit deze repository
overzetten naar de VM. Dat maakt het makkelijker om de machine te configeren en scripts uit te voeren.

Maak een map waar de bestanden komen te staan:

```bash
mkdir /home/docent/repo
```

Ga naar jouw werkstation en kopieer de bestanden via de netwerk share naar deze repo. Zorg dat de bestanden en mappen in de root van deze repo in de map `/home/docent/repo` staan (dus niet nog een map lager).

Veel scripts leunen op een `/app` folder. Het installatiescript (deel 1) maakt deze map aan en zet de juiste
rechten. 

Nu moet je 3 installatie scripts draaien:

* basis installatie
  * software voor LDAP
  * configuratie LDAP
  * identiteiten maken in LDAP (accounts, fake informatie, avatars)
* installatie webserver en websites
* installatie achtergrond proces (user provisioning)

```bash
/home/docent/repo/vm/scripts/install.sh
/home/docent/repo/vm/scripts/install2.sh
/home/docent/repo/vm/scripts/install3.sh
```

# Configureer LDAP 

###
# Admin:  cn=admin,dc=NHLStenden,dc=com
# Password = test12345!
#
####
