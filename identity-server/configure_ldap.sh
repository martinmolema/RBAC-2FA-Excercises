#!/bin/bash
# Run from Docker build

# Stel de domeinnaam in
# Debconf-instellingen voor OpenLDAP
cat <<EOF | debconf-set-selections
slapd slapd/domain string NHLStenden.com
slapd shared/organization string NHL Stenden University of Applied Sciences
slapd slapd/backend select MDB
slapd slapd/password1 password test12345!
slapd slapd/password2 password test12345!
slapd slapd/no_configuration boolean false
slapd slapd/move_old_database boolean true
slapd slapd/purge_database boolean false
slapd slapd/allow_ldap_v2 boolean false
slapd slapd/dump_database select when needed
EOF

