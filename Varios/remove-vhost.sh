#!/bin/bash

# -------------------------------------------------
# Script: remove-vhost.sh
# Propósito: Eliminar COMPLETAMENTE un VirtualHost
#             (directorio ~/www/<nombre>, archivo VirtualHost,
#             enlace en sites-enabled y entrada en /etc/hosts)
# Requisitos: Apache instalado, sudo para editar configuraciones
# Versión: 1.1 (2024-04) - compatible con Linux Mint (Apache 2.4+)
# -------------------------------------------------

# 1. Verificar que se ejecuta con sudo (necesario para editar configuraciones)
if [[ $EUID -ne 0 ]]; then
   echo "❌ Uso: sudo $0 nombre_del_proyecto" >&2
   echo "   Ejemplo: sudo $0 javascript" >&2
   exit 1
fi

# 2. Parámetro: nombre del proyecto (ej. "javascript", "worldcode")
PROJECT_NAME="$1"
if [[ -z "$PROJECT_NAME" ]]; then
   echo "❌ Error: Debes especificar el nombre del proyecto (ej. sudo $0 javascript)" >&2
   exit 1
fi

# 3. Validar nombre (solo letras, números, guiones; coincide con el nombre usado en create-vhost.sh)
if ! [[ "$PROJECT_NAME" =~ ^[a-zA-Z0-9-]+$ ]]; then
   echo "❌ Error: El nombre del proyecto debe contener solo letras, números y guiones (-). Ejemplo: 'my-app', 'web2024'" >&2
   exit 1
fi

# 4. Formatear nombre del dominio (ej. "javascript" → "javascript.test")
DOMAIN="${PROJECT_NAME}.test"

# 5. Rutas estándar (coherentes con create-vhost.sh)
PROJECT_DIR="${HOME}/www/${PROJECT_NAME}"          # Directorio del proyecto (ya modificado en tu script)
VHOST_FILE="/etc/apache2/sites-available/${PROJECT_NAME}.conf"
ENABLED_LINK="/etc/apache2/sites-enabled/${PROJECT_NAME}.conf"

# 6. Verificar que el archivo VirtualHost exista
if [[ ! -f "$VHOST_FILE" ]]; then
   echo "ℹ️ No se encontró el archivo VirtualHost: $VHOST_FILE"
   echo "   (Quizás ya fue eliminado o el nombre es incorrecto)"
fi

# 7. Verificar que el enlace en sites-enabled exista
if [[ -L "$ENABLED_LINK" ]]; then
   echo "🔗 Encontrado enlace activo en /etc/apache2/sites-enabled/: $ENABLED_LINK"
else
   echo "ℹ️ No hay enlace activo en sites-enabled para este proyecto (ya está deshabilitado)"
fi

# 8. Eliminar entrada de /etc/hosts (solo la línea exacta del dominio)
if grep -q "\.${DOMAIN}\s" /etc/hosts; then
   echo "🔗 Eliminando entrada de /etc/hosts: 127.0.0.1 ${DOMAIN}"
   # Elimina SOLO la línea que contiene "${DOMAIN}" (sin duplicar eliminación)
   sed -i "/\.${DOMAIN}/d" /etc/hosts
else
   echo "ℹ️ La entrada de /etc/hosts para ${DOMAIN} ya no existe (no se hizo nada aquí)"
fi

# 9. Eliminar el enlace en sites-enabled (si existe)
if [[ -L "$ENABLED_LINK" ]]; then
   echo "🗑️ Eliminando enlace activo en /etc/apache2/sites-enabled/: $ENABLED_LINK"
   rm "$ENABLED_LINK"
fi

# 10. Eliminar el archivo VirtualHost en sites-available (opcional pero recomendado)
if [[ -f "$VHOST_FILE" ]]; then
   echo "🗑️ Eliminando archivo VirtualHost en /etc/apache2/sites-available/: $VHOST_FILE"
   rm "$VHOST_FILE"
fi

# 11. Eliminar directorio del proyecto (solo si está vacío o confirmas)
if [[ -d "$PROJECT_DIR" ]]; then
   echo "📁 Verificando directorio del proyecto: $PROJECT_DIR"
   # Verificar si hay archivos (si no, borrar sin confirmación; si hay, preguntar)
   if ls -A "$PROJECT_DIR" >/dev/null 2>&1; then
       echo ""
       echo "⚠️ El directorio $PROJECT_DIR NO ESTÁ VACÍO."
       echo "   Contenido actual:"
       ls -A "$PROJECT_DIR"
       echo ""
       read -p "¿Eliminar el directorio $PROJECT_DIR y todos sus archivos? (s/n): " -n 1 -r
       if [[ ! "$REPLY" =~ ^[Yy]$ ]]; then
           echo "❌ Cancelado: El directorio no se eliminó."
           exit 0
       fi
   fi
   echo "🗑️ Eliminando directorio del proyecto: $PROJECT_DIR"
   rm -rf "$PROJECT_DIR"
else
   echo "ℹ️ El directorio del proyecto $PROJECT_DIR ya no existe (ya fue eliminado anteriormente)."
fi

# 12. Reiniciar Apache para aplicar cambios
systemctl restart apache2
echo "🔄 Apache reiniciado exitosamente"

# 13. Mensaje final claro y útil
echo ""
echo "✅ ¡VirtualHost eliminado COMPLETAMENTE! 🗑️"
echo "   Dominio: ${DOMAIN}"
echo "   Directorio: $PROJECT_DIR (eliminado)"
echo "   VirtualHost: $VHOST_FILE (eliminado)"
echo "   Enlace en sites-enabled: $ENABLED_LINK (eliminado)"
echo "   /etc/hosts: entrada ${DOMAIN} eliminada"
echo ""
echo "💡 Recuerda:"
echo "   • Para volver a crear: sudo create-vhost.sh $PROJECT_NAME"
echo "   • Si olvidaste el nombre: 'ls ~/www/' para ver proyectos existentes"
echo "   • Si el directorio no se eliminó (por tener archivos), vuelve a ejecutar el script y responde 's' al prompt"

exit 0
