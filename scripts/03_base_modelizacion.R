#FASE II

#Construcción de la base territorial

library(tidyverse)
library(readr)
library(readxl)

#1. Carga de datos procesados
#Importar las bases de datos de renta y vivienda ya procesadas
dataset_renta <- read_csv(
  "data/processed/dataset_renta.csv"
)

dataset_vivienda <- read_csv(
  "data/processed/dataset_vivienda.csv"
)

#2. Construcción de las variables territoriales

#2.1. Precio medio de la vivienda en 2024
#Calcular el precio medio anual por provincia
precio_2024 <- dataset_vivienda %>%
  filter(año == 2024) %>%
  group_by(provincia) %>%
  summarise(
    precio_medio_anual = mean(precio_m2, na.rm = TRUE),
    .groups = "drop"
  )

#2.2. Renta media del hogar en 2024
#Seleccionar la renta media de cada provincia y expresarla en miles de euros
renta_2024 <- dataset_renta %>%
  filter(año == 2024) %>%
  select(provincia, renta_media_hogar) %>%
  mutate(
    renta_miles = renta_media_hogar / 1000
  ) %>%
  select(provincia, renta_miles)

#2.3. Variación de la población entre 2020 y 2024
#Seleccionar la población del primer trimestre de 2020
poblacion_inicio <- dataset_vivienda %>%
  filter(año == 2020, trimestre == 1) %>%
  select(provincia, poblacion_2020 = poblacion)

#Seleccionar la población del primer trimestre de 2024
poblacion_final <- dataset_vivienda %>%
  filter(año == 2024, trimestre == 1) %>%
  select(provincia, poblacion_2024 = poblacion)

#Unir los datos de ambos años y calcular la variación porcentual
variacion_poblacion <- poblacion_inicio %>%
  inner_join(poblacion_final, by = "provincia") %>%
  mutate(
    variacion_poblacion =
      ((poblacion_2024 - poblacion_2020) /
         poblacion_2020) * 100
  ) %>%
  select(provincia, variacion_poblacion)

#2.4. Actividad hipotecaria en 2024
#Calcular el número de hipotecas, la población media y el importe total por provincia
hipotecas_2024 <- dataset_vivienda %>%
  filter(año == 2024) %>%
  group_by(provincia) %>%
  summarise(
    hipotecas_anuales = sum(numero_hipotecas, na.rm = TRUE),
    poblacion_media_2024 = mean(poblacion, na.rm = TRUE),
    importe_total_hipotecas = sum(importe_hipotecas, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  mutate(
    hipotecas_por_1000 =
      (hipotecas_anuales / poblacion_media_2024) * 1000,
    
    importe_medio_hipotecario =
      (importe_total_hipotecas / hipotecas_anuales) * 1000
  )

#2.5. Integración de las variables
#Unir las variables calculadas en una única base por provincia
base_modelizacion <- precio_2024 %>%
  left_join(renta_2024, by = "provincia") %>%
  left_join(variacion_poblacion, by = "provincia") %>%
  left_join(
    hipotecas_2024 %>%
      select(
        provincia,
        hipotecas_anuales,
        poblacion_media_2024,
        hipotecas_por_1000,
        importe_medio_hipotecario
      ),
    by = "provincia"
  )

#3. Visualización y validación de la base final

#Consultar la estructura y los datos de la base de modelización
glimpse(base_modelizacion)
View(base_modelizacion)

#3.1. Comprobación de las dimensiones de la base
dim(base_modelizacion)

#3.2. Número de provincias
n_distinct(base_modelizacion$provincia)

#3.3. Comprobación de provincias duplicadas
base_modelizacion %>%
  count(provincia) %>%
  filter(n > 1)

#3.4. Comprobación de valores ausentes
colSums(is.na(base_modelizacion))

#3.5. Comprobación de valores negativos o iguales a cero en los denominadores
base_modelizacion %>%
  filter(
    poblacion_media_2024 <= 0 |
      hipotecas_anuales <= 0
  )

#3.6. Resumen estadístico de la base de modelización
summary(base_modelizacion)

#3.7. Guardar la base de modelización
write_csv(
  base_modelizacion,
  "data/processed/base_modelizacion.csv"
)