# HinData
FinPlus Analytics Challenge: solución de analítica de clientes para una entidad financiera ficticia. Pipeline reproducible en PySpark (Docker), calidad de datos, EDA y KPIs, modelo de Machine Learning evaluado frente a un baseline y dashboard ejecutivo. Fundamentos de Big Data 

## Dashboard (Tableau)
El dashboard se hace en Tableau Desktop con los ficheros que genera el notebook `06_export_tableau.ipynb`.

### Generar los ficheros
Desde la raíz del proyecto, en PowerShell. La primera vez, o después de cambiar `docker/requirements.txt`, hay que construir la imagen:

```powershell
docker compose build
```

Pipeline completo. Ejecuta los notebooks 01 a 05 solo si falta alguna de sus salidas en `Data/processed/`, y después el 06:

```powershell
docker compose run --rm pyspark bash /home/jovyan/scripts/run_pipeline.sh
```

Solo el notebook 06, si únicamente ha cambiado la exportación:

```powershell
docker compose run --rm pyspark bash /home/jovyan/scripts/run_pipeline.sh 06
```

No hace falta abrir Jupyter. El notebook 06 tarda unos 2 minutos. El pipeline completo, entre 45 y 75 minutos, sobre todo por los modelos del notebook 05. Si un notebook falla, el script se para y muestra el error. Antes de lanzarlo hay que cerrar Tableau si tiene abierto algún `.hyper`, porque Windows no deja sobrescribirlo.

### Dónde están
En `Data/tableau/`, que no se sube al repositorio:

| Fichero | Una fila por | Contenido |
|---|---|---|
| `clientes.hyper` | cliente (162.977) | Tabla final del notebook 03 |
| `predicciones.hyper` | cliente del conjunto de prueba (32.596) | Puntuación, decil de riesgo y marca del modelo del notebook 05 |
| `tarjetas_mensual.hyper` | mes (96) | Tarjetas activas, saldo medio, pago medio y uso del límite (notebook 04, sección 7) |
| `kpis.hyper` | KPI (8) | KPIs del notebook 04, sección 8 |

Cada `.hyper` tiene un `.csv` con el mismo contenido, solo por si algún `.hyper` no se abre.

### Abrirlos en Tableau
1. Conectar > A un archivo > Más... y elegir `Data/tableau/clientes.hyper`.
2. Añadir `predicciones.hyper` y relacionarlo con clientes por `CLIENT_ID` (clientes 1 — 0..1 predicciones). Las predicciones solo cubren el conjunto de prueba, el 20 % de los clientes. El resto sale con nulos en esos campos.
3. `tarjetas_mensual.hyper` y `kpis.hyper` ya están agregados y no tienen `CLIENT_ID`. Se abren como fuentes de datos separadas.
4. El libro se guarda como `.twb` (se versiona). Los `.twbx` no se suben porque llevan los datos dentro.
