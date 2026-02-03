#!/bin/bash

IF_INTERNA="enp0s8"
IF_EXTERNA="enp0s3"

iptables -F
iptables -t nat -F

# Ativa o encaminhamento de pacotes (IP Forwarding)
echo 1 > /proc/sys/net/ipv4/ip_forward

# Políticas padrão
iptables -P INPUT DROP
iptables -P FORWARD DROP
iptables -P OUTPUT ACCEPT

# Liberar interface de loopback
iptables -A INPUT -i lo -j ACCEPT

# Manter conexões estabelecidas e relacionadas
iptables -A INPUT -m state --state ESTABLISHED,RELATED -j ACCEPT
iptables -A FORWARD -m state --state ESTABLISHED,RELATED -j ACCEPT

# Redirecionamento da rede interna para externa
iptables -A FORWARD -i $IF_INTERNA -o $IF_EXTERNA -j ACCEPT
iptables -t nat -A POSTROUTING -o $IF_EXTERNA -j MASQUERADE

# Permitir tráfego NTP (porta udp 123)
iptables -A INPUT -p udp --dport 123 -j ACCEPT
iptables -A OUTPUT -p udp --sport 123 -j ACCEPT
iptables -A FORWARD -p udp --dport 123 -j ACCEPT
iptables -A FORWARD -p udp --sport 123 -j ACCEPT

# Liberar DNS
iptables -A FORWARD -p udp --dport 53 -j ACCEPT
iptables -A FORWARD -p tcp --dport 53 -j ACCEPT
iptables -A FORWARD -p udp --sport 53 -j ACCEPT
iptables -A FORWARD -p tcp --sport 53 -j ACCEPT

# Liberar HTTP e HTTPS
iptables -A FORWARD -p tcp --dport 80 -j ACCEPT
iptables -A FORWARD -p tcp --dport 443 -j ACCEPT
iptables -A FORWARD -m state --state ESTABLISHED,RELATED -j ACCEPT

# SSH
iptables -A INPUT -p tcp --dport 22 -j ACCEPT