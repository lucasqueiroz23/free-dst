#!/bin/sh

service netif restart # reiniciar as configuracoes de interface de rede
service routing restart # reiniciar as configuracoes de roteamento
service ipfw restart # reiniciar as configuracoes de firewall, necessario para o NAT
service isc-dhcpd restart # reiniciar as configuracoes de dhcp 
