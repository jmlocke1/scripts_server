#!/bin/bash

# -------------------------------------------------
# Script: create-vhost.sh
# Propósito: Crear un VirtualHost para un proyecto
#             con nombre de dominio personalizado (ej. javascript.test)
# Requisitos: Apache instalado, sudo para editar /etc/apache2/sites-available/
# Versión: 1.0 (2024-04) - compatible con Linux Mint (Apache 2.4+)
# -------------------------------------------------

# 1. Verificar que se ejecuta con sudo (necesario para editar configuraciones)
if [[ $EUID -eq 0 ]]; then
    echo "❌ No se debe iniciar este script con sudo"
    echo "❌ Uso: $0 nombre_del_proyecto" >&2
    exit 1    
fi

# 2. Parámetro: nombre del proyecto (ej. "javascript", "worldcode")
PROJECT_NAME="$1"
if [[ -z "$PROJECT_NAME" ]]; then
   echo "❌ Error: Debes especificar el nombre del proyecto (ej. $0 javascript)" >&2
   echo "   Ejemplo: $0 javascript" >&2
   exit 1
fi

# 3. Validar nombre (solo letras, números, guiones; sin .test en el nombre base)
if ! [[ "$PROJECT_NAME" =~ ^[a-zA-Z0-9-]+$ ]]; then
   echo "❌ Error: El nombre del proyecto debe contener solo letras, números y guiones (-). Ejemplo: 'my-app', 'web2024'" >&2
   exit 1
fi

# 4. Formatear nombre del dominio (ej. "javascript" → "javascript.test")
DOMAIN="${PROJECT_NAME}.test"

# 5. Ruta del archivo VirtualHost (estándar en Apache 2.4+)
VHOST_FILE="/etc/apache2/sites-available/${PROJECT_NAME}.conf"

# 6. Ruta del directorio del proyecto (en ~/www por defecto; se puede cambiar)
PROJECT_DIR="${HOME}/www/${PROJECT_NAME}"

# 7. Crear directorio del proyecto si no existe
mkdir -p "$PROJECT_DIR"
echo "📁 Creando directorio del proyecto: $PROJECT_DIR"

# 8. Crear el VirtualHost (contenido mínimo y funcional)
sudo bash -c "cat > "$VHOST_FILE" <<EOF
<VirtualHost *:80>
    ServerName ${DOMAIN}
    DocumentRoot ${PROJECT_DIR}
    
    # Habilitar contenido estático (CSS, JS, imágenes)
    <Directory ${PROJECT_DIR}>
        Options -Indexes +FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>
    
    # Log básico (opcional pero recomendado)
    ErrorLog \${APACHE_LOG_DIR}/${PROJECT_NAME}-error.log
    CustomLog \${APACHE_LOG_DIR}/${PROJECT_NAME}-access.log combined
</VirtualHost>
EOF"
echo "📄 Creando VirtualHost: $VHOST_FILE"

# 9. Habilitar el VirtualHost (enlazar a sites-enabled)
sudo ln -sf "$VHOST_FILE" "/etc/apache2/sites-enabled/${PROJECT_NAME}.conf"
echo "🔗 Habilitando VirtualHost en /etc/apache2/sites-enabled/"

# 10. Añadir entrada al archivo /etc/hosts (para resolver .test localmente)
#     (solo se hace una vez por dominio; evita duplicados)
if ! grep -q "\.${DOMAIN}\s" /etc/hosts; then
    sudo echo "127.0.0.1 ${DOMAIN}" >> /etc/hosts
    echo "🔗 Añadiendo ${DOMAIN} → 127.0.0.1 en /etc/hosts"
else
    echo "ℹ️ ${DOMAIN} ya está en /etc/hosts (no se añade duplicado)"
fi

# 11. Reiniciar Apache para aplicar cambios
sudo systemctl restart apache2
echo "🔄 Apache reiniciado exitosamente"

# 12. Mensaje final claro y útil
echo ""
echo "✅ ¡VirtualHost creado exitosamente! 🎉"
echo "   Dominio: ${DOMAIN}"
echo "   Directorio: $PROJECT_DIR"
echo "   Accede en el navegador: http://${DOMAIN}"
echo ""
echo "💡 Recordatorios:"
echo "   • Usa http://${DOMAIN} para acceder al proyecto."
echo "   • El directorio de proyecto es: ${PROJECT_DIR}"
echo "   • Para editar archivos: cd $PROJECT_DIR"
echo "   • Para deshabilitar: sudo a2disable ${PROJECT_NAME} && rm /etc/apache2/sites-enabled/${PROJECT_NAME}.conf"
echo "   • Para eliminar todo: rm -rf $PROJECT_DIR && rm -f $VHOST_FILE && grep -v "\.${DOMAIN}\s" /etc/hosts > /tmp/hosts && mv /tmp/hosts /etc/hosts"

exit 0
