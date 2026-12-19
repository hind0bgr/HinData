#!/usr/bin/env bash
# Ejecuta los notebooks sin abrir Jupyter y deja los ficheros de Tableau en Data/tableau/.
#
# Se lanza dentro del contenedor (ver README, sección "Dashboard (Tableau)"):
#   bash /home/jovyan/scripts/run_pipeline.sh       -> 01 a 05 si faltan sus salidas, y después 06
#   bash /home/jovyan/scripts/run_pipeline.sh 06    -> solo el 06
#
# Los notebooks se ejecutan en su sitio (--inplace): quedan guardados con sus salidas,
# igual que si se ejecutaran celda a celda en Jupyter. Si un notebook falla, no se
# sobrescribe y el script se para.

set -euo pipefail

NOTEBOOKS=/home/jovyan/work
PROCESSED=/home/jovyan/data/processed
TABLEAU=/home/jovyan/data/tableau
MODO="${1:-auto}"

hora() { date +%H:%M:%S; }

ejecutar() {
    local nb="$1"
    local inicio=$SECONDS
    echo "[$(hora)] Ejecutando $nb ..."
    if ! jupyter nbconvert --to notebook --execute --inplace \
            --ExecutePreprocessor.timeout=-1 "$NOTEBOOKS/$nb" > "/tmp/${nb%.ipynb}.log" 2>&1; then
        echo
        echo "ERROR: ha fallado $nb. Últimas líneas del registro:"
        echo "------------------------------------------------------------"
        grep -v -E '^\s+at |^INFO|WARN' "/tmp/${nb%.ipynb}.log" | tail -n 40
        echo "------------------------------------------------------------"
        echo "Corrige el error y vuelve a lanzar el script. Los notebooks anteriores ya están hechos."
        exit 1
    fi
    echo "[$(hora)] OK $nb ($(( (SECONDS - inicio) / 60 )) min $(( (SECONDS - inicio) % 60 )) s)"
}

# Las mismas entradas que comprueba el notebook 06
existe() { [ -f "$PROCESSED/$1" ] || [ -f "$PROCESSED/$1/_SUCCESS" ]; }

case "$MODO" in
    auto)
        if existe behavioural_clean && existe clientes_final && existe predicciones_test.parquet; then
            echo "Data/processed/ ya tiene las salidas de 01 a 05: solo se ejecuta el 06."
        else
            echo "Faltan salidas en Data/processed/: se ejecutan los notebooks 01 a 05 y después el 06."
            echo "El 05 (modelos) es el más largo: puede tardar entre 30 y 60 minutos."
            for nb in 01_ingesta.ipynb 02_calidad.ipynb 03_integracion.ipynb 04_eda.ipynb 05_ml.ipynb; do
                ejecutar "$nb"
            done
        fi
        ;;
    06)
        echo "Solo se ejecuta el notebook 06."
        ;;
    *)
        echo "Uso: run_pipeline.sh [06]"
        exit 2
        ;;
esac

ejecutar 06_export_tableau.ipynb

echo
echo "[$(hora)] Terminado. Ficheros en Data/tableau/:"
ls -lh "$TABLEAU"
