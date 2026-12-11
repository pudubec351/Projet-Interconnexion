set -e
# pc_P1 : PC du salarié à domicile, derrière la box
ip link set eth1 up
dhclient -v eth1