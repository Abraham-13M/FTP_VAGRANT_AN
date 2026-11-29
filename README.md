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

## Provisionamiento del servidor FTP

Para configurar el servidor FTP he utilizado vsftpd. He creado los usuarios ana y juan, configurado sus permisos y utilizado Ansible Vault para almacenar los hashes de sus contraseñas de forma cifrada.

![Archivo cifrado con Ansible Vault](capturas/10-ansible-vault.png)

Después ejecuto el playbook para instalar y configurar el servidor FTP, incluyendo la generación de un certificado autofirmado.

![Provisionamiento FTP](capturas/11-ansible-ftp.png)

### Problema durante la configuración

Aunque el playbook terminó sin errores, al comprobar el estado de vsftpd vi que el servicio no estaba activo.

Para solucionarlo cambié el formato de los saltos de línea de los archivos de configuración de CRLF a LF y volví a ejecutar el playbook.

Finalmente compruebo que el servicio está activo, el puerto está abierto y los usuarios pertenecen a los grupos correspondientes.

![Comprobacion del servidor FTP](capturas/12-comprobacion-ftp.png)

### Pruebas con FileZilla

Para comprobar el funcionamiento del servidor FTP utilizo FileZilla y me conecto a ftp.abraham.test mediante FTP explícito sobre TLS.

Al conectarme aparece el certificado autofirmado que he generado mediante Ansible.

![Certificado TLS](capturas/13-certificado-tls.png)

Me conecto con el usuario ana y compruebo que puedo acceder al directorio /var/www/html.

![Conexion de ana](capturas/14-conexion-ana.png)

A continuación, modifico una copia del archivo index.html y la subo mediante FileZilla, sobrescribiendo el archivo que se encuentra en el servidor.

![Subida del archivo](capturas/15-subida-ftp-ana.png)

Finalmente accedo desde el navegador a www.abraham.test y compruebo que los cambios se muestran correctamente.

![Pagina web modificada](capturas/16-web-modificada-ftp.png)

### Pruebas con el usuario juan

Me conecto mediante FileZilla con el usuario juan y compruebo que solamente tiene acceso a su directorio personal.

![Conexion de juan](capturas/17-conexion-juan.png)

Intento acceder al directorio /var/www/html, pero el servidor me devuelve el error 550, por lo que compruebo que el enjaulamiento funciona correctamente.

![Enjaulamiento de juan](capturas/18-enjaulamiento-juan.png)

### Comprobacion del acceso anonimo

Por ultimo, intento conectarme al servidor FTP de forma anonima y compruebo que el servidor rechaza la conexion mediante TLS.

![Acceso anonimo rechazado](capturas/19-acceso-anonimo.png)

## Despliegue desde cero

Para comprobar que la práctica se puede reproducir, he clonado el repositorio en otra carpeta y he creado las máquinas virtuales de nuevo.

Antes de ejecutar `vagrant up`, es necesario crear un fichero llamado `vault_pass.txt` en la raíz del proyecto con la contraseña maestra de Ansible Vault. Este fichero no se incluye en GitHub por seguridad.

Durante el despliegue tuve que corregir la sintaxis de requirements.yml, especificar una versión compatible de community.crypto y corregir el fichero de la contraseña de Vault.

Finalmente consigo ejecutar automáticamente los tres playbooks desde el script ansible.sh.

![Despliegue final](capturas/21-despliegue-final.png)

Compruebo nuevamente el funcionamiento de Ansible y de los servicios DNS, web y FTP.

![Comprobaciones finales](capturas/22-comprobaciones-finales.png)

## Conclusion

Con esta práctica he aprendido a utilizar Vagrant y Ansible para crear máquinas virtuales y configurar diferentes servicios de forma automática.

También he aprendido a configurar un servidor FTP seguro mediante TLS, gestionar los permisos de los usuarios y utilizar Ansible Vault para proteger las contraseñas.

Durante la práctica me he encontrado con varios errores de configuración, resolución DNS y autenticación que he ido solucionando hasta conseguir que todos los servicios funcionen correctamente.