# Roteiro do trabalho 2 de FRC

## Membros da Equipe

| Nome completo                     | Matrícula |
|:--------------------------------- |:---------:|
| DANIEL DOS SANTOS BARROS DE SOUSA | 211030980 |
| PEDRO SAMPAIO DIAS ROCHA          | 211043745 |
| LUCAS HENRIQUE LIMA DE QUEIROZ    | 190091703 |

## Ambiente

- Sistema operacional: `FreeBSD 14.2`.

- Arquitetura do processador: `amd64`.

- Capacidade de memória RAM: 4GB.

- Aplicações demandadas: `isc-dhcp server` para configuração do servidor DHCP.
  
  Para instalar o servidor DHCP, use o comando `pkg install isc-dhcp44-server`. É necessário estar conectado à Internet para fazê-lo.

## Arquivos

Os arquivos abaixo são os que configuramos para o trabalho.
A versão completa deles encontra-se neste repositório.

- `/etc/rc.conf`: Arquivo de configurações globais do sistema.
  No `rc.conf`, é feita a configuração do DHCP, NAT, DNS, subrede, interfaces de rede, routing e firewall.

- `/etc/natd.conf`: Configurações do NAT.
  No arquivo `natd.conf`, é realizada a configuração do NAT.

- `/etc/sysctl.conf`: Configurações do kernel.
  No arquivo `sysctl.conf`, é realizada a configuração do routing e do firewall.

- `/usr/local/etc/dhcpd.conf`: Configurações do DHCP.
  No arquivo `dhcpd.conf`, é configurado o servidor DHCP, contendo o range de endereços possíveis e os endereços estáticos.

- `/boot/loader.conf`: Arquivo para configurar o boot loader.
  No arquivo `loader.conf`, é configurado o bootloader. No nosso contexto, configurá-lo é necessário para ligar o firewall.

Além destes, criamos um script shell `setup.sh` para nos auxiliar no desenvolvimento do trabalho. Basicamente, esse script reiniciará as configurações do DHCP, NAT e roteamento. Ele facilitou na progressão, visto que, ao alterar os arquivos acima, bastava executá-lo e todas as configurações seriam salvas. O único caso em que isso não funciona é com configurações no arquivo `loader.conf` (configurações do bootloader). Neste caso, é necessário utilizar o comando `reboot` para reiniciar o sistema.

## Roteiro para implementação da rede LAN

Antes de tudo, é necessário conectar o computador à Internet. No nosso contexto, faremos isso com o uso de um cabo ethernet conectado à rede do laboratório LDS.
As etapas estão descritas abaixo. Caso algum dos arquivos citados não exista, basta criá-los e prosseguir normalmente com o roteiro.

### Habilitação do roteamento e criação da sub-rede

Definimos nossa sub-rede como sendo 10.0.0.0/16. O gateway default (o computador com FreeBSD) estará no endereço 10.0.0.1.

No arquivo `/etc/rc.conf`, adicione as seguintes linhas:

```
gateway_enable="YES" # habilitar o ip forwarding.
ifconfig_re0="inet DHCP" # configuração da interface de rede WAN
ifconfig_ue0="inet 10.0.0.1 netmask 255.255.0.0" # configuração da interface de rede para a subrede LAN
```

No arquivo `/etc/sysctl.conf`, adicione a seguinte linha:

```
net.inet.ip.forwarding=1 # habilitar o roteamento
```

OBS: a linha do arquivo `sysctl.conf` faz, basicamente, a mesma coisa que a linha `gateway_enable="YES"` do arquivo `rc.conf`, que é habilitar o ip forwarding.

Neste momento, use os seguintes comandos para reiniciar as configurações de interface de rede e roteamento:

```sh
service netif restart 
service routing restart 
```

Ou, simplesmente, execute o script `setup.sh`.

### Implementação do servidor DHCP

O DHCP é um protocolo que serve, resumidamente, para que dispositivos que se conectem a uma rede recebam um endereço de IP nela. 
No nosso contexto, adicionaremos IPs estáticos aos computadores dos membros do grupo e IPs dinâmicos a quaisquer outros computadores. 
Utilizaremos o `isc-dhcp-server` para realizar a configuração do servidor. Instruções de instalação estão na seção "Ambiente", no começo deste texto.

No arquivo `/etc/rc.conf`, adicione as seguintes linhas:

```
dhcpd_enable="YES" # habilitar o servidor DCHP
dhcpd_ifaces="ue0" # a interface do DHCP deve ser a LAN, para que o client receba um IP ao conectar via ethernet
```

No arquivo `/usr/local/etc/dhcpd.conf`, adicione as seguintes linhas: 

```
default-lease-time 600; # 5 minutos de lease time
max-lease-time 7200; # 2 horas de lease time maximo
option domain-name "local.lan"; # dominio padrao de busca
option domain-name-servers 192.168.133.1, 8.8.8.8; # os servidores serao o definido no trabalho e o publico da google

subnet 10.0.0.0 netmask 255.255.0.0 {
    range 10.0.0.5 10.0.0.10; # intervalo de enderecamento dinamico
    option routers 10.0.0.1; # gateway padrao 
    option broadcast-address 10.0.255.255; # endereco de broadcast
}

# abaixo, estao as configuracoes de enderecamento
# fixo DHCP para as maquinas que utilizamos. 
# A chave 'hardware ethernet' indica o MAC
# Address, e a chave 'fixed-address' indica
# o endereco IP estatico que aquela interface recebera
# do servidor DCHP

host maquina_daniel {
    hardware ethernet C8:4B:D6:13:C7:F6;
    fixed-address 10.0.0.2;
}

host maquina_pedro {
    hardware ethernet 8C:80:E9:32:1E:50;
    fixed-address 10.0.0.3;
}

host maquina_lucas {
    hardware ethernet 98:83:89:F7:25:BD;
    fixed-address 10.0.0.4;
}
```

Neste momento, use o seguinte comando para reiniciar a configuração do servidor DHCP:

```sh
service isc-dhcpd restart 
```

Ou, simplesmente, execute o script `setup.sh`.

No cliente que recebe o IP, use o comando `cat /var/lib/dhcp/dhclient.leases` para verificar o tempo que aquele IP irá durar.

### Implementação do NAT

No arquivo `/etc/rc.conf`, adicione as seguintes linhas:

```
natd_enable="YES" # habilitar o NAT
natd_interface="re0" # essa deve ser a interface conectada na WAN
natd_flags="-f /etc/natd.conf" # caminho do arquivo de configuração do NAT

firewall_enable="YES" # a configuração do firewall é necessária para uso correto do NAT, pois é o firewall que habilita o NAT.
firewall_type="OPEN"
```

No arquivo `/etc/sysctl.conf`, adicione as seguintes linhas:

```
# configuracoes de firewall para o NAT
options IPFIREWALL
options IPFIREWALL_DEFAULT_TO_ACCEPT
options IPFIREWALL_VERBOSE
options IPDIVERT
```

No arquivo `/etc/natd.conf`, adicione as seguintes linhas: 

```
# de acordo com o enunciado do trabalho, devemos 
# fazer o mapeamento da porta 8080 do cliente 
# utilizado para a porta 80 da subrede criada.
redirect_port tcp 10.0.0.4:8080 80
```

OBS: neste momento, mapeamos o a porta 8080 do IP definido estaticamente via DHCP(acima) para a porta 80. No caso, se for outro IP, essa linha deve ser alterada com o IP correto.

No arquivo `/boot/loader.conf`, adicione as seguintes linhas: 
```
ipfw_load="YES" # habilitar o NAT
ipdivert_load="YES" # habilitar o NAT
net.inet.ip.fw.default_to_accept="1" # habilitar o NAT
```

Neste momento, estamos habilitando o Firewall no boot. Portanto, é preciso utilizar o comando `reboot` para habilitar essas mudanças. 

## Como validar a configuração da rede LAN

### 1. Testes para NAT:
#### 1.1 Verificação de Conectividade
- **Ping**: A partir de um cliente na LAN, execute um `ping` para um endereço conhecido dentro do NAT e para o gateway da rede (`192.168.133.1`) e confirme se há resposta.

  ```
  ping 192.168.133.1
  ```

- **Traceroute**: Utilize `traceroute` para mapear o caminho dos pacotes e verificar se o tráfego está passando corretamente pelo roteador.

  ```
  traceroute <destino>
  ```

- **Teste de Isolamento**: Tente acessar dispositivos em outras redes (fora da LAN privada). 

**Observação:** A rede da UNB filtra pacotes. Portanto, os clientes na LAN devem enviar pacotes ICMP apenas para dispositivos fora do NAT, mas dentro da rede da UNB.

### 2. Testes para DHCP

#### 2.1 Reserva de Endereço Fixo

- **Teste de Reserva**: Reinicie um cliente configurado para receber sempre o mesmo IP via reserva DHCP e confirme se o endereço atribuído permanece constante conforme esperado.

#### 2.2 Atribuição de Endereço IP

- **Verificação do IP**: Certifique-se de que o endereço IP atribuído ao cliente está dentro do intervalo correto da LAN e de acordo com as configurações do servidor DHCP.

Utilize o comando:

```
ifconfig
```

#### 2.3 Análise dos Logs DHCP

- **Acesso aos Logs**: Verifique os arquivos de log do servidor DHCP (`/var/log/messages`). Busque entradas relacionadas às concessões de IP para validar a operação do serviço.

### 3. Testes para DNAT

#### 3.1 Redirecionamento de Porta

1. **Preparação**:
	- No cliente da **LAN**, inicie um serviço **TCP** na porta **8080** utilizando `netcat` (`nc`):
		```
		nc -lvnp 8080
		```
3. **Teste de Conexão**:
	- A partir de um equipamento na rede WAN, tente acessar o serviço usando ferramentas como telnet ou netcat:
	- **Exemplo com telnet**:
		```
		telnet <IP_WAN> 80
		```
	- **Exemplo com netcat**:
		```
		nc -v <IP_WAN> 80
		```
4. **Verificação do Redirecionamento**:
	-   Confirme que a conexão foi corretamente encaminhada para a porta 8080 no cliente da LAN.
	-   Isso pode ser validado por meio da resposta do servidor TCP ou analisando os logs do serviço no cliente.

#### 3.2 Monitoramento de Pacotes

- **Ferramenta de Análise**: Utilize `tcpdump` no roteador e no cliente para capturar pacotes e verificar se o tráfego está sendo redirecionado corretamente da porta 80 para a porta 8080.

  ```
  tcpdump -i <interface> port 80 or port 8080
  ```

## Limitações conhecidas

- A configuração da sub-rede é cabeada, ou seja, não há como entrar na sub-rede via WiFi.
- A configuração do servidor DHCP é IPv4. Os dispositivos conectados não receberão um IPv6.
- O servidor DHCP fornecerá 3 IPs estáticos e 6 IPs dinâmicos, totalizando um total de 9 dispositivos diferentes que podem ser conectados à rede.
- Não é uma limitação funcional, mas nosso sistema operacional FreeBSD não estava configurado com encoding ABNT. Por isso, algumas palavras no código comentado estão com grafia incorreta (exemplo: "enderecamento" ao invés de "endereçamento").
