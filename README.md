# Análisis estadístico de la evolución del mercado de la vivienda en España (2020-2026) con R

Proyecto académico de la asignatura **Análisis Estadístico Avanzado** del Grado en Gestión de la Información y Contenidos Digitales de la **Universidad Carlos III de Madrid**.

El estudio analiza la evolución del valor tasado de la vivienda y sus diferencias territoriales, e incorpora información sobre la renta de los hogares, la actividad hipotecaria, los tipos de interés y la población.

**Autoras:** Lucía Oliva Fernández y Eva Pérez García.  
**Curso académico:** 2026-2027.  
**Estado:** análisis completado.

## 1. Objetivos

El objetivo general es estudiar la evolución del mercado de la vivienda en España entre 2020 y 2026 y explorar su relación con factores económicos y demográficos.

Los objetivos específicos son:

- Integrar información de distintas fuentes oficiales en bases de datos comparables.
- Revisar y documentar la calidad de los datos.
- Describir la evolución del valor tasado y sus diferencias entre territorios.
- Analizar la distribución de la renta media por hogar.
- Examinar la asociación entre renta y valor tasado.
- Incorporar el estudio de la actividad hipotecaria y las condiciones de financiación.

El trabajo tiene un enfoque descriptivo y exploratorio. Las asociaciones observadas no se interpretan como relaciones causales.

## 2. Fuentes de información

| Información | Organismo |
|---|---|
| Valor tasado de la vivienda libre | Ministerio de Vivienda y Agenda Urbana |
| Índice de Precios de Vivienda | Instituto Nacional de Estadística |
| Número e importe de hipotecas | Instituto Nacional de Estadística |
| Población | Instituto Nacional de Estadística |
| Renta neta media por hogar | Instituto Nacional de Estadística |
| Renta de Navarra en 2020 | Instituto de Estadística de Navarra - Nastat |
| Tipos de interés | Banco de España |

Fuentes principales:

- [Valor tasado de la vivienda](https://datos.gob.es/es/catalogo/e05233601-valor-tasado-de-la-vivienda)
- [Índice de Precios de Vivienda](https://www.ine.es/jaxiT3/Tabla.htm?t=79563)
- [Estadística de Hipotecas](https://www.ine.es/jaxiT3/Tabla.htm?t=76317)
- [Estadística Continua de Población (datos definitivos hasta 2024)](https://www.ine.es/jaxiT3/Tabla.htm?t=56945)
- [Estadística Continua de Población (datos provisionales de 2025 y 2026)](https://www.ine.es/jaxiT3/Tabla.htm?t=59589&L=0)
- [Indicadores de renta media y mediana](https://www.ine.es/jaxiT3/Tabla.htm?t=53689&L=0)
- [Tipos de interés aplicados por las entidades de crédito](https://datos.bde.es/datos/es/datasets/000/007.html)

Las referencias completas y las particularidades de cada fuente se documentan en el informe académico.

## 3. Bases de datos

### Base trimestral: `dataset_vivienda.csv`

Contiene **1.352 observaciones y 11 variables**, correspondientes a las 50 provincias y las ciudades autónomas de Ceuta y Melilla durante 26 trimestres.

**Cobertura:** primer trimestre de 2020 a segundo trimestre de 2026.

| Variable | Contenido |
|---|---|
| `codigo_provincia` | Identificador territorial |
| `provincia` | Nombre del territorio |
| `comunidad_autonoma` | Comunidad autónoma |
| `año` | Año de referencia |
| `trimestre` | Trimestre de referencia |
| `precio_m2` | Valor tasado de la vivienda libre, en €/m² |
| `indice_precios_vivienda` | Índice de Precios de Vivienda |
| `numero_hipotecas` | Número de hipotecas constituidas sobre viviendas |
| `importe_hipotecas` | Importe agregado de las hipotecas, en la unidad de la fuente |
| `tipo_interes` | Tipo de interés de la serie seleccionada |
| `poblacion` | Población del territorio |

Aunque la estructura de la base es provincial, algunos indicadores tienen otra escala geográfica. El IPV procede de información autonómica y el tipo de interés presenta un mismo valor para todos los territorios de cada trimestre. Estas repeticiones deben tenerse en cuenta al analizar los datos.

### Base anual: `dataset_renta.csv`

Contiene **260 observaciones y 3 variables**, correspondientes a los mismos 52 territorios durante cinco años.

**Cobertura:** 2020–2024.

| Variable | Contenido |
|---|---|
| `provincia` | Nombre del territorio |
| `año` | Año de referencia |
| `renta_media_hogar` | Renta neta media anual por hogar, en euros |

## 4. Preparación y calidad de los datos

El proceso de preparación incluye:

- Adaptación de formatos, delimitadores y codificaciones.
- Conversión de las variables numéricas.
- Homogeneización de identificadores territoriales y temporales.
- Integración de las fuentes.
- Revisión de valores ausentes y duplicados.
- Identificación de observaciones potencialmente atípicas.

### Valores ausentes

Para completar la cobertura de población, se incorporó un archivo complementario con información de 2025 y 2026.

Posteriormente, se aplicó interpolación lineal a los valores ausentes de población, ordenando las observaciones por territorio y fecha. No se realizó extrapolación. Se estimaron 104 valores correspondientes al segundo y cuarto trimestre de 2020 en los 52 territorios.

El dato de renta de Navarra en 2020 se completó con información de Nastat. Su procedencia diferente se documenta como una limitación de comparabilidad.

### Duplicados

Se revisaron tanto las filas completamente duplicadas como las claves que identifican cada observación:

- Base trimestral: provincia, año y trimestre.
- Base anual: provincia y año.

Las comprobaciones documentadas no detectaron duplicados.

### Valores atípicos

Se utilizaron límites basados en el rango intercuartílico:

- **Posibles valores atípicos:** por debajo de Q1 − 1,5 × IQR o por encima de Q3 + 1,5 × IQR.
- **Posibles valores atípicos extremos:** por debajo de Q1 − 3 × IQR o por encima de Q3 + 3 × IQR.

La detección estadística no se consideró motivo suficiente para eliminar una observación.

En las comparaciones anuales de vivienda (2020 y 2025) y renta (2020 y 2024) no se detectaron valores extremos según el criterio de 3 × IQR, aplicado por separado a cada año.

## 5. Análisis realizados

### Valor tasado de la vivienda

- Cálculo de medias anuales por territorio.
- Comparación descriptiva entre 2020 y 2025 mediante medidas de posición y dispersión.
- Diagramas de caja con la media señalada.
- Cálculo de la variación porcentual acumulada por territorio.
- Histograma de las variaciones porcentuales.
- Mapa de la distribución territorial del crecimiento.
- Identificación de los tres territorios con mayor y menor crecimiento.
- Análisis de la evolución trimestral de los seis territorios seleccionados.

Se utiliza 2025 como último año completo para la comparación anual. Las series trimestrales incluyen los datos disponibles hasta 2026-T2.

### Renta neta media por hogar

- Comparación descriptiva entre 2020 y 2024.
- Cálculo de medidas de posición y dispersión.
- Diagramas de caja.
- Detección y revisión de valores potencialmente atípicos y extremos.
- Mapa de la distribución territorial de la renta en 2024.

### Relación entre renta y vivienda

- Integración de ambas variables por territorio y año.
- Comparación de la renta media por hogar y el valor tasado de la vivienda en 2020 y 2024.
- Diagramas de dispersión con escalas comunes.
- Ajuste y representación de rectas de regresión lineal.
- Cálculo y comparación de las correlaciones de Pearson.

Las rectas de regresión se representan dentro del intervalo de renta observado en cada año. Los resultados permiten estudiar la asociación entre ambas variables, sin establecer relaciones causales.

### Relación entre población y vivienda

Se comparó el crecimiento de la población con la variación del valor tasado de la vivienda por territorio. Este análisis permite observar si las provincias y ciudades autónomas que ganaron más población también tendieron a registrar mayores subidas del valor tasado.

### Regresión lineal múltiple y análisis de grupos

Para estudiar las diferencias territoriales en 2024, se compararon tres modelos de regresión lineal. Se incorporaron de forma progresiva la renta media por hogar, la variación de la población y el número de hipotecas por cada 1.000 habitantes. La variable analizada fue el valor tasado medio de la vivienda en euros por metro cuadrado.

También se aplicaron dos métodos de agrupación, el método jerárquico de enlace promedio y *K-means*, para identificar territorios con perfiles similares de renta, valor tasado, crecimiento demográfico y actividad hipotecaria.

## 6. Principales resultados

### Evolución del valor tasado

Entre 2020 y 2025, el valor tasado medio de la vivienda aumentó en los 52 territorios analizados. La variación media territorial fue del 24,45 %, con un mínimo del 5,09 % y un máximo del 53,13 %. Málaga, Islas Baleares y Valencia registraron los mayores crecimientos. Palencia, Zamora y Ciudad Real registraron los menores.

### Renta de los hogares y acceso a la vivienda

Entre 2020 y 2024, la renta media territorial por hogar pasó de 30.707,56 € a 37.939,33 €, un aumento del 23,55 %. En 49 de los 52 territorios, la renta media por hogar creció más que el valor tasado. Valencia, Málaga y Madrid fueron las excepciones. La correlación entre la renta y el valor tasado fue positiva en ambos años y pasó de 0,752 en 2020 a 0,819 en 2024.

En esos mismos años, a escala nacional, el esfuerzo hipotecario teórico aumentó del 29,7 % al 34,8 % de la renta del hogar entre el cuarto trimestre de 2020 y el cuarto trimestre de 2024. Este dato aporta contexto a la comparación territorial. La vivienda podía representar una proporción menor de la renta media y, al mismo tiempo, financiar su compra podía exigir una parte mayor de los ingresos. [Observatorio de Vivienda y Suelo, boletín 56, tabla 6.6](https://publicaciones.transportes.gob.es/downloadcustom/sample/4096#page=51).

### Diferencias territoriales en 2024

En la regresión, la renta media por hogar presentó la asociación positiva más consistente con el valor tasado. La actividad hipotecaria también mostró una asociación positiva y estadísticamente significativa en el modelo completo. La variación de la población perdió significación al incorporar la actividad hipotecaria. El modelo completo dio cuenta del 72,9 % de la variabilidad territorial observada en el valor tasado medio de 2024.

En el análisis con *K-means*, los territorios con mayor crecimiento demográfico y más hipotecas por habitante formaron un grupo distinto del que presentó las rentas y los valores tasados medios más altos. Este resultado ayuda a distinguir entre los territorios donde se concentra el crecimiento demográfico y la actividad hipotecaria y aquellos donde la vivienda alcanza un valor tasado más alto.

## 7. Herramientas utilizadas

El tratamiento y análisis se desarrolla en **R**, utilizando RStudio como entorno de trabajo.

Paquetes utilizados en los scripts:

- `readr`: importación de archivos.
- `dplyr`, `tidyr` y `stringr`: transformación y organización de datos.
- `ggplot2`: elaboración de gráficos.
- `mapSpain` y `sf`: obtención y tratamiento de cartografía.
- `psych`: análisis descriptivo y correlaciones.
- `car`: diagnóstico de modelos mediante el cálculo del VIF.
- `cluster`: análisis de conglomerados y coeficiente de silueta.
- `factoextra`: representación del círculo de correlaciones del análisis de componentes principales.
- `tidyverse`: conjunto de herramientas para manipular y analizar datos.
- `readxl`: importación de archivos Excel.

También se utilizan funciones de R base para estadísticos, diagramas de caja, histogramas, correlaciones y regresión lineal.

## 8. Ejecución del proyecto

### 8.1. Descargar el repositorio

1. Pulsar **Code → Download ZIP** en GitHub.
2. Descomprimir el archivo descargado.
3. Conservar la estructura de carpetas:

```text
analisis-vivienda-espana-r-main/
├── analisis-vivienda-espana-r-main.Rproj
├── data/
│   ├── raw/
│   └── processed/
├── scripts/
│   ├── 01_preparacion_datos.R
│   ├── 02_analisis_estadistico.R
│   ├── 03_base_modelizacion.R
│   ├── 04_modelos_regresion.R
│   └── 05_clustering.R
└── README.md
```

El archivo de población 2020–2024 se distribuye como
`data/raw/poblacion_2020_2024.zip` debido a su tamaño.
El script lo descomprime automáticamente en una carpeta temporal;
no es necesario extraerlo manualmente.

### 8.2. Abrir el proyecto en RStudio

1. Abrir RStudio.
2. Seleccionar **File → Open Project**.
3. Buscar el archivo `analisis-vivienda-espana-r-main.Rproj`, situado en la carpeta principal del repositorio.
4. Abrir el archivo para cargar el proyecto en RStudio.

RStudio establecerá automáticamente la carpeta principal del proyecto como directorio de trabajo. Por tanto, las rutas de los scripts parten de esa ubicación. Por ejemplo, `data/processed/dataset_vivienda.csv` indica la ubicación del archivo dentro del proyecto.

### 8.3. Instalar los paquetes

Ejecutar en la consola de RStudio:

```r
install.packages(c(
  "tidyverse", "readxl", "psych", "car",
  "cluster", "mapSpain", "sf", "factoextra"
))
```

La instalación solo es necesaria la primera vez o si alguno
de los paquetes no está disponible.

### 8.4. Ejecutar los scripts

**Primero: preparación de los datos**

Abrir `scripts/01_preparacion_datos.R` y pulsar **Source**.

El script importa los datos originales de `data/raw/`,
realiza su preparación y guarda las bases resultantes en:

- `data/processed/dataset_vivienda.csv`
- `data/processed/dataset_renta.csv`

**Después: análisis estadístico**

Abrir `scripts/02_analisis_estadistico.R` y pulsar **Source**.

Este script importa las bases procesadas y realiza los cálculos,
tablas y gráficos del análisis. Los gráficos pueden consultarse
en la pestaña **Plots** de RStudio.

También pueden ejecutarse los scripts por bloques mediante
**Run** o **Ctrl + Enter**, respetando el orden de las instrucciones.

**A continuación: construcción de la base de modelización**

Abrir `scripts/03_base_modelizacion.R` y pulsar **Source**.

El script construye y guarda `data/processed/base_modelizacion.csv`.

**Por último: regresión y análisis de conglomerados**

Ejecutar `scripts/04_modelos_regresion.R` y `scripts/05_clustering.R`, en cualquier orden, después de generar la base de modelización.

### 8.5. Comprobar los resultados

Después de ejecutar el segundo script, comprobar:

```r
dim(dataset_vivienda)
dim(dataset_renta)

colSums(is.na(dataset_vivienda))
colSums(is.na(dataset_renta))
```

Los resultados esperados son:

- Vivienda: **1.352 filas y 11 columnas**.
- Renta: **260 filas y 3 columnas**.
- Ningún valor ausente en ambas bases procesadas.

Para comprobar la ejecución desde una sesión limpia,
seleccionar **Session → Restart R** antes de ejecutar cada script.
El segundo script debe poder funcionar por sí solo a partir
de los CSV procesados, sin depender de objetos del primero.

### Si aparece un error

- Comprobar que el repositorio se ha descomprimido.
- Comprobar que el proyecto está abierto desde la carpeta principal.
- Verificar que los nombres de los archivos coinciden con las rutas
  indicadas en los scripts.
- Si aparece «objeto no encontrado», comprobar si una instrucción
  anterior ha fallado o no se ha ejecutado.
- Detenerse en el primer error y revisar su mensaje antes de continuar.

### Tipografía y sistema operativo

Los gráficos utilizan Times New Roman. El script incluye:

```r
windowsFonts(TNR = windowsFont("Times New Roman"))
```

Esta configuración es específica de Windows. En otros sistemas debe adaptarse el registro de la fuente y las referencias a `"TNR"`.

La obtención de cartografía mediante `mapSpain` puede requerir conexión a internet en la primera ejecución.

## 9. Consideraciones para interpretar los resultados

- Los importes monetarios son nominales y no están ajustados por inflación.
- El valor tasado no equivale necesariamente al precio de compraventa.
- Los estadísticos territoriales asignan el mismo peso a cada provincia o ciudad autónoma.
- Las medias territoriales no describen las desigualdades entre hogares de un mismo territorio.
- Los resultados provinciales no permiten extraer conclusiones sobre hogares individuales.
- La selección de los seis territorios extremos no representa al conjunto del país.
- Los datos de 2026 corresponden únicamente a los dos primeros trimestres.
- Las observaciones de población interpoladas son estimaciones.
- El dato complementario de Navarra en 2020 requiere considerar su comparabilidad.
- Las correlaciones y regresiones utilizadas tienen finalidad exploratoria y no demuestran causalidad.

## 10. Documentación y uso de IA

El informe académico documenta las fuentes, las decisiones metodológicas, los resultados y las limitaciones del estudio.

La declaración de uso de inteligencia artificial generativa se incluye en el anexo correspondiente del informe.

## 11. Atribución de los datos

Los datos proceden de los organismos indicados y su reutilización está sujeta a las condiciones de cada fuente. La publicación de este repositorio no modifica dichas condiciones.

La elaboración de las bases integradas, el código de análisis y la interpretación de los resultados forman parte del trabajo académico de las autoras.

## Copyright y condiciones de uso

© 2026 Lucía Oliva Fernández y Eva Pérez García. Todos los derechos reservados sobre las aportaciones originales del proyecto.

Salvo autorización expresa de las autoras o los usos permitidos por la legislación aplicable, no se permite reproducir, modificar ni redistribuir el código, el informe y las visualizaciones originales.

Los datos de terceros conservan sus propias licencias y condiciones de reutilización. Este aviso no atribuye a las autoras derechos sobre los datos ni sobre la cartografía utilizados.

La disponibilidad pública del repositorio no implica la concesión de una licencia de código abierto.
