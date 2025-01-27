# Roteiro do trabalho 2 de FRC

## Membros da Equipe

| Nome completo                     | Matrícula |
|:--------------------------------- |:---------:|
| DANIEL DOS SANTOS BARROS DE SOUSA | 211030980 |
| PEDRO SAMPAIO DIAS ROCHA          | 211043745 |
| LUCAS HENRIQUE LIMA DE QUEIROZ    | 190091703 |

## Ambiente

- Sistema operacional: `FreeBSD 14.2`

- Arquitetura do processador: `amd64`

- Memória RAM: 4GB

- Aplicações demandadas: `isc-dhcp server` para configuração do servidor DHCP
  
  Para instalar o servidor DHCP, use o comando `pkg install isc-dhcp44-server`. É necessário estar conectado à Internet para fazê-lo.


## Arquivos

Os arquivos abaixo são os que configuramos para o trabalho.

- `/etc/rc.conf`: Arquivo de configurações globais do sistema   
  No `rc.conf`, é feita a configuração do DHCP, NAT, DNS, subrede, interfaces de rede, routing e firewall.

- `/etc/natd.conf`: Configurações do NAT
  No arquivo `natd.conf`, é realizada a configuração do NAT.

- `/etc/sysctl.conf`: Configurações do kernel
  No arquivo `sysctl.conf`, é realizada a configuração do routing e do firewall.

- `/usr/local/etc/dhcpd.conf`: Configurações do DHCP
  No arquivo `dhcpd.conf`, é configurado o servidor DHCP, contendo o range de endereços possíveis e os endereços estáticos.

- `/boot/loader.conf`: Arquivo para configurar o boot loader
  No arquivo `loader.conf`, é configurado o bootloader. No nosso contexto, configurá-lo é necessário para ligar o firewall.


Além destes, criamos um script shell `setup.sh` para nos auxiliar no desenvolvimento do trabalho. Basicamente, esse script reiniciará as configurações do DHCP, NAT e roteamento. Ele facilitou na progressão, visto que, ao alterar os arquivos acima, bastava executá-lo e todas as configurações seriam salvas. O único caso em que isso não funciona é com configurações no arquivo `loader.conf` (configurações do bootloader). Neste caso, é necessário utilizar o comando `reboot` para reiniciar o sistema.

## Como implementar a rede LAN

Antes de tudo, é necessário conectar o computador à Internet. No nosso contexto, faremos isso com o uso de um cabo ethernet conectado à rede do laboratório LDS.

### Habilitação do roteamento

### Criação da sub-rede

### Implementação do servidor DHCP

### Implementação do NAT

## Como validar a configuração da rede LAN 

## Limitações conhecidas
