# Makerun

Un script para crear archivos .run autocontenido. Los rchivo .run  es simplemente un script de shell (.sh) al que se le ha cambiado la extensión y, opcionalmente, se le ha añadido un bloque binario embebido (por ejemplo, un tarball con los ficheros reales). El truco clásico es usar el “here-document” para que el propio script se extraiga.

El objetivo es que el usuario lo descargue y al lanzarlo:
* Se autodescomprima
* Ejecute el instalador/la lógica que contenga,
* No requiera desempaquetar nada a mano.

# Instalación

```bash
sudo ./makerun.sh -i
```


# Uso

```bash
makerun -c <folder>
```