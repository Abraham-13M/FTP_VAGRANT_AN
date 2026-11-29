FTP con Vagrant y Ansible

El proyecto consiste en crear y configurar un entorno de servidores utilizando Vagrant y Ansible.
Hay que configurar tres maquinas virtuales, un servidor DNS, un servidor web y FTP seguro, y un nodo de control Ansible para automatizar la configuración.

Las herramientas que vamos a utilizar para la practica son:
- Github: gestionaremos el repositorio y los cambios del proyecto.
  Crearemos un repositorio para subir los archivos del proyecto, y realizaremos un commit por cada archivo realizado.
  <img width="1916" height="993" alt="image" src="https://github.com/user-attachments/assets/f7de4923-4229-4d51-9e7b-5d10e175d1ed" />

- Vagrant: creación y administración de maquinas virtuales.
  <img width="536" height="207" alt="image" src="https://github.com/user-attachments/assets/8ed6dac0-f8e8-452d-b9e5-e792dd12d8c0" />

- Ansible: Automatizaremos la instalación

## Infraestructura con Vagrant

He configurado tres máquinas virtuales utilizando Debian Bookworm.

| Máquina | Dirección IP | Función |
| --- | --- | --- |
| dns | 192.168.57.5 | Servidor DNS |
| negocio | 192.168.57.7 | Servidor web y FTP |
| ansible | 192.168.57.6 | Nodo de control |

Una vez configurado el Vagrantfile, ejecuto `vagrant up` para crear las máquinas virtuales y `vagrant status` para comprobar su estado.

![Estado de las máquinas virtuales](capturas/01-vagrant-status.png)

## Configuración de Ansible

En el fichero `ansible.cfg` he configurado el usuario vagrant y el inventario que utilizará Ansible por defecto. También he desactivado la comprobación de identidad de los servidores SSH para facilitar las conexiones durante esta práctica.

En `inventory.yml` he añadido las direcciones IP de los servidores dns y negocio, junto con la ruta de sus respectivas claves privadas.

Desde el nodo controlador ejecuto `ansible-inventory --graph` para comprobar que Ansible reconoce las dos máquinas.

![Inventario de Ansible](capturas/02-ansible-inventory.png)

Después ejecuto `ansible all -m ping` para comprobar la conexión con los servidores. Como se puede observar, los dos devuelven pong, por lo que la conexión funciona correctamente.

![Comprobación de Ansible](capturas/03-ansible-ping.png)