# 2026-05-04 17:33:31 by RouterOS 7.21.4
# system id = TY7cgIiBG/I
#
/interface ethernet
set [ find default-name=ether1 ] comment="WAN to host" disable-running-check=\
    no
set [ find default-name=ether2 ] comment="LAN to homelab" \
    disable-running-check=no
/ip pool
add name=lan-pool ranges=10.10.10.100-10.10.10.200
/ip address
add address=10.10.10.1/24 comment="LAN gateway" interface=ether2 network=\
    10.10.10.0
/ip dhcp-client
add interface=ether1
/ip dhcp-server
add address-pool=lan-pool interface=ether2 name=lan-dhcp
/ip dhcp-server network
add address=10.10.10.0/24 dns-server=10.10.10.1,1.1.1.1 gateway=10.10.10.1
/ip dns
set allow-remote-requests=yes servers=1.1.1.1,8.8.8.8
/ip firewall filter
add action=accept chain=input comment="accept established" connection-state=\
    established,related
add action=accept chain=input comment="accept LAN" in-interface=ether2
add action=accept chain=input comment="accept icmp" protocol=icmp
add action=drop chain=input comment="drop everything else"
add action=accept chain=forward comment="forward established" \
    connection-state=established,related
add action=accept chain=forward comment="LAN -> WAN" in-interface=ether2 \
    out-interface=ether1
add action=drop chain=forward comment="drop other forward"
/ip firewall nat
add action=masquerade chain=scrnat comment="LAN to WAN" out-interface=ether1
/system identity
set name=homelab-edge
