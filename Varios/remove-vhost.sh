#!/bin/bash

# -------------------------------------------------
# Script: remove-vhost.sh
# Propósito: Eliminar COMPLETAMENTE un VirtualHost
#             (solo muestra lista de proyectos activos cuando el nombre es inválido o no se proporciona)
# Requisitos: Apache instalado, ejecutar el script como usuario normal, sin sudo
# Versión: 1.2 (2024-04) - compatible con Linux Mint (Apache 2.4+)
# -------------------------------------------------

# 1. Verificar que se ejecuta con sudo
if [[ $EUID -eq 0 ]]; then
    echo "❌ No se debe iniciar este script con sudo"
    echo "❌ Uso: $0 nombre_del_proyecto" >&2
    exit 1    
fi

# 2. Parámetro: nombre del proyecto
PROJECT_NAME="$1"
if [[ -z "$PROJECT_NAME" ]]; then
   # Caso 1: No se escribió ningún nombre → MOSTRAR LISTA DE PROYECTOS ACTIVOS
   echo "⚠️ No se especificó el nombre del proyecto."
   echo "🔍 Lista de VirtualHosts activos (proyectos):"
   ls /etc/apache2/sites-enabled/ 2>/dev/null | grep -E '\.conf$' | sed 's/.*\///' | grep -v '^default$'
   echo ""
   echo "❌ Por favor, especifica el nombre del proyecto (ej. sudo $0 javascript) y ejecuta el script de nuevo."
   exit 1
fi

# 3. Validar nombre (solo letras, números, guiones)
if ! [[ "$PROJECT_NAME" =~ ^[a-zA-Z0-9-]+$ ]]; then
   echo "❌ Error: El nombre debe contener solo letras, números y guiones (-). Ejemplo: 'my-app', 'web2024'" >&2
   exit 1
fi

# 4. Formatear dominio
DOMAIN="${PROJECT_NAME}.test"

# 5. Rutas estándar
PROJECT_DIR="${HOME}/www/${PROJECT_NAME}"
VHOST_FILE="/etc/apache2/sites-available/${PROJECT_NAME}.conf"
ENABLED_LINK="/etc/apache2/sites-enabled/${PROJECT_NAME}.conf"

# 6. Verificar si el VirtualHost está activo (archivo + enlace existen)
VHOST_EXISTS=false
if [[ -f "$VHOST_FILE" ]]; then
   VHOST_EXISTS=true
fi
if [[ -L "$ENABLED_LINK" ]]; then
   VHOST_EXISTS=true
fi

# 7. Si el nombre es inválido (archivo o enlace NO existen), MOSTRAR LISTA DE PROyectos ACTIVOS
if [[ "$VHOST_EXISTS" == false ]]; then
   echo "⚠️ No se encontró el VirtualHost para '$PROJECT_NAME' (archivo o enlace no existen)."
   echo "🔍 Lista de VirtualHosts activos (proyectos):"
   ls /etc/apache2/sites-enabled/ 2>/dev/null | grep -E '\.conf$' | sed 's/.*\///' | grep -v '^default$'
   echo ""
   echo "❌ Por favor, verifica el nombre exacto (ej. 'javascript', no 'javazcript') y ejecuta el script de nuevo."
   exit 1
fi

# 8. Eliminar entrada de /etc/hosts (solo la línea del dominio)
if grep -q "\.${DOMAIN}\s" /etc/hosts; then
   echo "🔗 Eliminando entrada de /etc/hosts: 127.0.0.1 ${DOMAIN}"
   sudo sed -i "/\.${DOMAIN}/d" /etc/hosts
else
   echo "ℹ️ La entrada de /etc/hosts para ${DOMAIN} ya no existe."
fi

# 9. Eliminar enlace en sites-enabled (si existe)
if [[ -L "$ENABLED_LINK" ]]; then
   echo "🗑️ Eliminando enlace activo en /etc/apache2/sites-enabled/: $ENABLED_LINK"
   sudo rm "$ENABLED_LINK"
fi

# 10. Eliminar archivo VirtualHost en sites-available (si existe)
if [[ -f "$VHOST_FILE" ]]; then
   echo "🗑️ Eliminando archivo VirtualHost en /etc/apache2/sites-available/: $VHOST_FILE"
   sudo rm "$VHOST_FILE"
fi

# 11. Eliminar directorio del proyecto (con prompt seguro)
if [[ -d "$PROJECT_DIR" ]]; then
   echo "📁 Verificando directorio del proyecto: $PROJECT_DIR"
   if ls -A "$PROJECT_DIR" >/dev/null 2>&1; then
         echo "⚠️ El directorio $PROJECT_DIR NO ESTÁ VACÍO."
         echo "   Contenido actual:"
         ls -A "$PROJECT_DIR"
         echo ""
         read -p "¿Eliminar el directorio $PROJECT_DIR y todos sus archivos? (s/n): " -n 1 -r
         if [[ ! "$REPLY" =~ ^[Ss]$ ]]; then
            echo "❌ Cancelado: El directorio no se eliminó."
         else
            echo "🗑️ Eliminando directorio del proyecto: $PROJECT_DIR"
            sudo rm -rf "$PROJECT_DIR"
         fi
   fi
   
else
   echo "ℹ️ El directorio del proyecto $PROJECT_DIR ya no existe."
fi

# 12. Reiniciar Apache
systemctl restart apache2
echo "🔄 Apache reiniciado exitosamente"

# 13. Mensaje final claro
echo ""
echo "✅ ¡VirtualHost eliminado COMPLETAMENTE! 🗑️"
echo "   Dominio: ${DOMAIN}"
echo "   Directorio: $PROJECT_DIR (eliminado)"
echo "   VirtualHost: $VHOST_FILE (eliminado)"
echo "   Enlace en sites-enabled: $ENABLED_LINK (eliminado)"
echo "   /etc/hosts: entrada ${DOMAIN} eliminada"
echo ""
echo "💡 Recuerda:"
echo "   • Para listar proyectos activos: ejecuta el script sin nombre (ej. sudo $0)"
echo "   • Para crear un nuevo proyecto: sudo create-vhost.sh nombre"
echo "   • Si olvidaste el nombre: 'ls ~/www/' o 'ls /etc/apache2/sites-enabled/'"

exit 0
