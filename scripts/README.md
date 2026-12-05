# Scripts de R

Esta carpeta contiene los scripts utilizados para preparar los datos y realizar los análisis estadísticos del proyecto.

## Archivos y orden de ejecución

1. **`01_preparacion_datos.R`**: importa las fuentes originales de `data/raw/`, prepara e integra los datos y realiza comprobaciones de calidad. Genera `dataset_vivienda.csv` y `dataset_renta.csv` en `data/processed/`.

2. **`02_analisis_estadistico.R`**: utiliza las bases procesadas para realizar los análisis de la Fase I. Calcula estadísticos descriptivos, estudia la evolución del valor tasado, la renta y la población, y analiza las relaciones entre estas variables mediante tablas y gráficos.

3. **`03_base_modelizacion.R`**: construye y comprueba la base territorial de modelización para 2024 a partir de las bases procesadas. Guarda el resultado en `data/processed/base_modelizacion.csv`.

4. **`04_modelos_regresion.R`**: utiliza la base de modelización para estimar y comparar tres modelos de regresión lineal múltiple. También realiza diagnósticos y calcula los valores ajustados del precio para los territorios analizados.

5. **`05_clustering.R`**: utiliza la base de modelización para realizar el análisis jerárquico y el método `K-means`. Compara distintas soluciones, caracteriza los grupos y representa los resultados mediante un análisis de componentes principales.

## Cómo ejecutar los scripts

Abre en RStudio el archivo `analisis-vivienda-espana-r-main.Rproj`, situado en la carpeta principal del repositorio. Ejecuta los scripts desde esa carpeta para que funcionen las rutas relativas a `data/raw/` y `data/processed/`.

El orden recomendado es ejecutar primero `01_preparacion_datos.R` y después `02_analisis_estadistico.R`. A continuación, ejecuta `03_base_modelizacion.R`. Una vez generado `base_modelizacion.csv`, puedes ejecutar `04_modelos_regresion.R` y `05_clustering.R` en cualquier orden.

Para ejecutar cada script, ábrelo en RStudio y pulsa **Source**. Los resultados se muestran en la consola y los gráficos en RStudio; los scripts no guardan automáticamente todos los gráficos como archivos.

## Paquetes necesarios

Instala los paquetes antes de ejecutar los scripts. Puedes hacerlo desde la consola de RStudio con:

```r
install.packages(c(
  "tidyverse",
  "readxl",
  "psych",
  "car",
  "cluster",
  "mapSpain",
  "sf",
  "factoextra"
))
