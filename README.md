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

## Provisionamiento del servidor DNS

Para configurar el servidor DNS he utilizado BIND9. Dentro de la carpeta dns he creado los archivos necesarios para configurar la zona directa y la zona inversa de abraham.test.

He añadido los registros A de dns y negocio, los alias CNAME de www y ftp y los registros PTR para la resolución inversa.

Desde el nodo controlador ejecuto el playbook:

`ansible-playbook dns/dns.yml`

Como se puede observar, todas las tareas se han ejecutado sin errores.

![Provisionamiento DNS](capturas/04-ansible-dns.png)

Para comprobar el funcionamiento del servidor he creado un fichero de pruebas con las consultas DNS y lo he ejecutado utilizando el comando dig.

![Pruebas DNS](capturas/05-pruebas-dns.png)

Los resultados muestran que tanto la resolución directa como la inversa funcionan correctamente.

## Provisionamiento del servidor web

Para el servidor web he utilizado Apache2, que se encuentra en la máquina negocio con la dirección IP 192.168.57.7.

He creado una página HTML sencilla y un playbook que instala Apache, copia la página al directorio /var/www/html y habilita el servicio.

Ejecuto el playbook desde el nodo controlador y compruebo que no se producen errores.

![Provisionamiento web](capturas/06-ansible-web.png)

También he creado un script de pruebas que utiliza curl para comprobar que el servidor devuelve correctamente el contenido de la página.

![Prueba con curl](capturas/07-pruebas-web.png)

Para acceder a la página mediante el nombre de dominio, he configurado como DNS preferido de Windows la dirección 192.168.57.5.

Compruebo mediante nslookup que www.abraham.test apunta correctamente al servidor negocio.

![Resolución del dominio](capturas/08-nslookup-web.png)

Finalmente accedo desde el navegador a www.abraham.test y compruebo que se muestra la página web que he creado.

![Acceso al servidor web](capturas/09-web-navegador.png)