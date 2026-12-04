# SCRIPTS VARIOS
En esta carpeta hay varios scripts de gran utilidad en el día a día

## create-vhosts.sh
Crea un virtual host para desarrollo web. Los virtual host se crean en la carpeta ~/www/. Los dominios tienen la extensión .test
### Instrucciones
create-vhost.sh  <dominio sin extensión>
Por ejemplo, si quieres crear el virtualhost con el dominio javascript.test, debes escribir:
``bash
./create-vhost.sh javascript
```

## remove-vhost.sh
Elimina un virtual host, si existe, y opcionalmente borra la carpeta que contiene el proyecto, si ésta contiene ficheros

## actualiza.sh
Actualiza las aplicaciones, tanto las del sistema como las de flatpak. También elimina los paquetes flatpak no usados