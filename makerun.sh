#!/usr/bin/bash

#################################################
# VARIABLES
#################################################

# Color
CR='\e[31m'; CG='\e[32m'; CY='\e[33m'; CB='\e[34m'; NC='\e[m'

# Mensages de estado
OK="[${CG} OK ${NC}]"
INFO="${CB} -> ${NC}"
ERROR="[${CR} ERROR ${NC}]"

REAL_PATH=$(realpath $0)

# Arguments
ARGS=(-i --install -m --make -h --help)


# MENSAGES HELP
MSG_ARGS="
${CG}-i, --install${NC} \t Instalar 'makerun' en el sistema, debe ejecutarlo
\t\t con privilegios de root.
${CG}-m, --make${NC} \t Crear el el archivo .run
${CG}-h, --help${NC} \t Esta ayuda"

MSG_HELP="Programa para crear ejecutable .run comprimiendo la carpeta a .tar.gz e integrandola al mismo.

Uso: ${CG}makerun -m ${CY}<folder>

<folder>${NC} Es el nombre de la carpeta sin '/' con el software y las instrucciones para instalar. Desde el propio archivo .run se puede recuperar el comprimido con el parametro -x.

Ej: ${CG}folder.run -x${NC}
$MSG_ARGS
"

#################################################
# LOGICA
#################################################

# Check if arguments exist
AGRS_FOUND=0
for i in "${ARGS[@]}"; do
    if [[ $1 == "$i" ]]; then AGRS_FOUND=1; break; fi
done

if [[ $AGRS_FOUND -eq 0 ]]; then
    echo -e "$ERROR El ${CG}$1${NC} Argumento no existe"
    echo -e "$MSG_ARGS"
    exit 1
fi

# Parametro -i --install ------------------------
if [[ "$1" == "-i" || "$1" == "--install" ]]; then
    # Comprobar si se ejecuta con privilegios
    if (( EUID != 0 )); then
        echo -e "$ERROR Ejecute el comando con privilegios de root"
        exit 1
    fi

    echo -en "$INFO Instalando 'makerun' ..... "
    cp "$REAL_PATH" "/usr/bin/makerun"
    chmod +x /usr/bin/makerun
    echo -e "$OK\nUso: ${CG}makerun -c <folder>\n"

    exit
fi

# Parametro -h --help ---------------------------
if [[ "$1" == "-h" || "$1" == "--help" ]]; then echo -e "$MSG_HELP"; exit 0; fi


# Parametro -m --make ---------------------------
if [[ "$1" == "-m" || "$1" == "--make" ]]; then 
    echo -en "$INFO Creando el archivo .run ..... "

    if [[ ! -d $2 ]]; then
        echo -e "\n$ERROR La carpeta ${CY}$2${NC} no existe"
        exit 1
    fi

APP="$2"
tar czf $APP.tar.gz $APP/

cat >$APP.run <<EOF
#!/usr/bin/bash

APP_NAME="$APP"

set -e
TEMP=\$(mktemp -d)

# Determinar a partir de qué línea empieza el tarball
ARCHIVE_LINE=\$(awk '/^__ARCHIVE_BELOW__/ {print NR + 1; exit 0; }' "\$0")
tail -n +\$ARCHIVE_LINE "\$0" | tar xzf - -C "\$TEMP"


if [[ "\$1" == "-h" || "\$1" == "--help" ]]; then
    echo -e "-h, --help \t Esta ayuda"
    echo -e "-x \t\t Extraer el tarball del .run"
    exit
fi
# Extraer el archivo .run
if [[ "\$1" == "-x" ]]; then
    tail -n +\$ARCHIVE_LINE \$0 > \$APP_NAME.tar.gz
    exit
fi

# Comprobar si se ejecuta con privilegios
if (( EUID != 0 )); then
    echo -e "[\e[31m ERROR \e[m] Ejecute el comando con privilegios de root"
    exit 1
fi

# Ejecutar el instalador (o lo que quieras)
bash "\$TEMP/$APP/install.sh"

# Limpiar temporales
rm -rf "\$TEMP"
exit

__ARCHIVE_BELOW__
EOF
fi

# Agregando el tarball, marcandolo como ejecutable y borrar el tarball
cat $APP.tar.gz >> $APP.run
chmod +x $APP.run
rm $APP.tar.gz
echo -e "$OK"
exit 0