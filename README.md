# HinData
FinPlus Analytics Challenge: analítica de clientes para una entidad financiera ficticia. Proyecto de la asignatura Fundamentos de Big Data.

## El problema de negocio

### Situación
FinPlus tiene 162.977 clientes y un 8,12 % de ellos tiene un contrato con incumplimiento. Ya usa sus propios scorings, pero quiere saber si con sus datos puede detectar mejor a los clientes con más riesgo para decidir a quién revisar primero.

### Decisión que queremos apoyar
Cuando un cliente sale marcado como de riesgo, un gestor revisa su expediente antes de conceder o ampliar un producto. El modelo ordena las revisiones, no aprueba ni rechaza a nadie.

### Alcance
Incluye:
- Carga, calidad e integración de los datos de clientes y de tarjetas.
- Análisis exploratorio e indicadores de la cartera.
- Un modelo que estima el riesgo de incumplimiento, comparado con referencias.
- Un dashboard para presentar los resultados.

No incluye:
- Decisiones automáticas de crédito.
- Puesta en producción ni actualización en tiempo real.
- Predecir cuándo se producirá un incumplimiento, porque los datos no tienen esa fecha.

### Preguntas
1. ¿Cómo es la cartera y en qué grupos hay más incumplimiento?
2. ¿Se puede identificar el riesgo mejor que con el scoring proactivo?
3. ¿Cuántos incumplimientos se encuentran revisando solo una parte de los clientes?
4. ¿Trata el modelo de forma distinta a algunos grupos?

### Restricciones
- Los datos son ficticios y son los únicos disponibles.
- No hay fecha del incumplimiento, así que la validación no puede ser temporal.
- Solo se pueden usar variables conocidas en el momento de contratar.
- El pipeline tiene que funcionar en un ordenador normal con Docker.

### Hipótesis
| Hipótesis | Resultado |
|---|---|
| Un modelo de Machine Learning ordena el riesgo mejor que el scoring proactivo | Se cumple: PR-AUC de 0,214 frente a 0,163 |
| La tasa de incumplimiento cambia según el producto | Se observa: 8,39 % en el producto 1 y 5,55 % en el 2 |
| La tasa de incumplimiento cambia según el nivel educativo | Se observa: 11,01 % con estudios primarios y 8,97 % con secundarios |
| Los datos de comportamiento mejoran mucho el modelo | No se cumple: la mejora es pequeña (de 0,214 a 0,245) |

Las diferencias entre grupos son descriptivas y no demuestran causas.

### Requisitos
Funcionales:
- Obtener para cada cliente evaluado una puntuación de riesgo, su decil y si queda marcado.
- Consultar los indicadores de la cartera y filtrarlos por producto, sexo y ocupación.

Técnicos:
- Proceso en PySpark dentro de Docker.
- Resultados reproducibles: semilla fija y los mismos clientes de prueba en cada ejecución.
- Los datos no se suben al repositorio.

### Criterios de éxito
| Criterio | Resultado actual |
|---|---|
| Superar al scoring proactivo en PR-AUC sin que se solapen los intervalos | Cumplido: 0,201 a 0,228 frente a 0,153 a 0,174 |
| Encontrar más incumplimientos que el scoring al revisar el 10 % de los clientes | Cumplido: 30 % frente a 24 % |
| Que cualquiera pueda repetir los resultados siguiendo este README | Cumplido: probado en una copia nueva del repositorio, con los mismos resultados |

El modelo tiene límites: de cada 100 clientes marcados incumplen unos 25, se quedan sin detectar unos 70 de cada 100 incumplimientos y con los pensionistas detecta muy pocos.

## Límites del modelo

### Pensionistas
El modelo casi no detecta los incumplimientos de los pensionistas. En el conjunto de prueba marca solo al 1,7 % de ellos y encuentra 7 de cada 100 de sus incumplimientos. Este grupo incumple menos que la media (5,1 % frente a 8,1 %), así que casi nunca llega al corte. Aun así, sus incumplimientos son alrededor de 1 de cada 9 del total.

Por eso el modelo no debe ser el único criterio con los pensionistas: para ellos se mantiene la revisión que FinPlus ya hace. Antes de usarlo en serio habría que estudiar un corte propio para este grupo y comprobarlo con datos nuevos.

### Sin validación en el tiempo
Los datos no dicen cuándo ocurrió cada incumplimiento, así que los clientes de entrenamiento y de prueba se separan al azar. No sabemos cómo funcionará el modelo con clientes de más adelante. Si FinPlus guarda la fecha, el primer paso sería probarlo con un periodo posterior.

### Las puntuaciones no son probabilidades
El modelo sirve para ordenar a los clientes de más a menos riesgo. Una puntuación de 0,70 no significa que el cliente tenga un 70 % de probabilidad de incumplir. Para usarla así habría que calibrarlo.

## Arquitectura y organización

### Esquema
```mermaid
flowchart LR
    A[CSV originales<br>clientes y tarjetas] --> B[Ingesta<br>notebook 01]
    B --> C[Calidad<br>notebook 02]
    C --> D[Integración<br>notebook 03]
    D --> E[Análisis y KPIs<br>notebook 04]
    D --> F[Modelo<br>notebook 05]
    D --> G[Exportación<br>notebook 06]
    E --> G
    F --> G
    G --> H[Dashboard<br>Tableau Public]
```

Los notebooks 01 a 06 se ejecutan dentro de un contenedor Docker. Los datos intermedios se guardan en Parquet en `Data/processed/` y los ficheros del dashboard en `Data/tableau/`. Ninguno se sube al repositorio.

### Por qué estas herramientas
| Herramienta | Para qué | Por qué |
|---|---|---|
| Docker | Entorno de trabajo | Todo el equipo usa las mismas versiones |
| PySpark | Carga, calidad e integración | Es la herramienta de la asignatura y permite crecer si hay más datos |
| Parquet | Guardar datos intermedios | Conserva los tipos y se lee más rápido que CSV |
| pandas y scikit-learn | Modelo | La tabla final tiene una fila por cliente y cabe en memoria |
| Tableau Public | Dashboard | Es gratuito y permite filtrar de forma visual |
| GitHub | Trabajo en equipo | Ramas, pull requests e historial |

### Equipo y tareas
| Persona | Tareas |
|---|---|
| Alfredo | Ingesta, calidad e integración de datos (notebooks 01 a 03) |
| Beltrán | Análisis exploratorio, KPIs y modelo (notebooks 04 y 05), versiones de Docker e integración de ramas |
| Hind | Arquitectura inicial, exportación y dashboard (notebook 06), script de ejecución, reproducibilidad y documentación |

### Calendario
| Fechas (2026) | Trabajo |
|---|---|
| 23 y 29 de noviembre | Repositorio y entorno inicial |
| 16 y 17 de diciembre | Ingesta, calidad e integración |
| 18 de diciembre | Análisis exploratorio y modelo |
| 19 y 20 de diciembre | Dashboard y documentación |
| Pendiente | Memoria y presentación |

### Forma de trabajar
Cada tarea se hace en una rama `feature/` o `fix/`. Los cambios pasan a `test` mediante pull request y, cuando todo está revisado, a `main`.

## Cómo ejecutar el proyecto

### Antes de empezar
Hace falta Docker. Copiar los ficheros originales en la carpeta `Data/`:
- `Data/CLIENTS.csv`
- `Data/BEHAVIOURAL.csv`

### Todo el pipeline
Desde la raíz del proyecto, en PowerShell. La primera vez, o si cambia `docker/requirements.txt`, hay que construir la imagen:

```powershell
docker compose build
```

Ejecuta los notebooks 01 a 05 solo si falta alguna de sus salidas en `Data/processed/`, y después el 06:

```powershell
docker compose run --rm pyspark bash /home/jovyan/scripts/run_pipeline.sh
```

Tarda entre 25 y 75 minutos según el ordenador, sobre todo por los modelos del notebook 05. Si un notebook falla, el proceso se para y muestra el error.

Para repetir solo la exportación (unos 2 minutos):

```powershell
docker compose run --rm pyspark bash /home/jovyan/scripts/run_pipeline.sh 06
```

### Notebooks
| Notebook | Qué hace |
|---|---|
| `01_ingesta` | Carga los CSV |
| `02_calidad` | Revisa y limpia los datos |
| `03_integracion` | Une clientes y comportamiento |
| `04_eda` | Análisis exploratorio y KPIs |
| `05_ml` | Entrena y evalúa los modelos |
| `06_export_tableau` | Genera los ficheros del dashboard |

## Dashboard (Tableau Public)
El notebook 06 deja los ficheros en `Data/tableau/`, que no se sube al repositorio:

| Fichero | Una fila por | Contenido |
|---|---|---|
| `clientes.csv` | cliente (162.977) | Tabla final del notebook 03 |
| `predicciones.csv` | cliente de prueba (32.596) | Puntuación, decil de riesgo y marca del modelo |
| `tarjetas_mensual.csv` | mes (96) | Tarjetas activas, saldo, pago y uso del límite |
| `kpis.csv` | KPI (8) | KPIs del notebook 04 |

Para abrirlos en Tableau Public:
1. Conectar `clientes.csv` como fichero de texto.
2. Añadir `predicciones.csv` y relacionarlo por `CLIENT_ID`. Solo cubre el 20 % de los clientes (el conjunto de prueba).
3. Abrir `tarjetas_mensual.csv` como fuente aparte.

El dashboard tiene dos páginas: visión general de la cartera y modelo de riesgo.

**Ver el dashboard:** [Visión general](https://public.tableau.com/app/profile/hind.bouguerra/viz/FinPlus-RiesgodeclientesHinData/Visingeneral) · [Modelo de riesgo](https://public.tableau.com/app/profile/hind.bouguerra/viz/FinPlus-RiesgodeclientesHinData/Modeloderiesgo)
