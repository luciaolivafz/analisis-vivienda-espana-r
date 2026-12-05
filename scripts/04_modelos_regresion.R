#REGRESIÓN LINEAL

library(tidyverse)
library(psych)
library(car)

#Registrar Times New Roman para los gráficos
windowsFonts(TNR = windowsFont("Times New Roman"))

#Definir un tema común para los gráficos del análisis
tema_grafico <- function() {
  theme_minimal(base_family = "TNR", base_size = 11) +
    theme(
      text = element_text(family = "TNR", color = "black"),
      plot.title = element_text(face = "bold", size = 12,
                                color = "black", hjust = 0.5),
      axis.title = element_text(face = "bold", size = 10),
      axis.text = element_text(size = 9, color = "black"),
      panel.grid.minor = element_blank(),
      panel.grid.major = element_line(color = "#E5E5E5",
                                      linewidth = 0.3),
      plot.background = element_rect(fill = "white", color = NA),
      panel.background = element_rect(fill = "white", color = NA)
    )
}

#1. Carga de la base de modelización
#Importar la base territorial construida en la fase anterior
datos_modelizacion <- read_csv("data/processed/base_modelizacion.csv")

#Comprobar la estructura, visualizar los datos y obtener un resumen de las variables
glimpse(datos_modelizacion)
View(datos_modelizacion)
summary(datos_modelizacion)

#2. Selección de las variables de los modelos
#Seleccionar la variable dependiente y las variables explicativas

variables_modelo <- datos_modelizacion %>%
  select(provincia, precio_medio_anual, renta_miles,
         variacion_poblacion, hipotecas_por_1000)

#Comprobar la estructura y el resumen estadístico de las variables seleccionadas
glimpse(variables_modelo)
summary(variables_modelo)

#3. Análisis exploratorio de las variables

#3.1. Diagrama de dispersión y relaciones entre variables
#Representar las relaciones entre las variables del modelo
par(family = "TNR", col = "black", col.axis = "black", col.lab = "black")

pairs.panels(
  variables_modelo %>%
    select(precio_medio_anual, renta_miles,
           variacion_poblacion, hipotecas_por_1000),
  gap = 0, bg = "#A6C8E5", pch = 21, col = "#365F91",
  hist.col = "#A6C8E5", density = TRUE, ellipses = TRUE
)

#3.2. Matriz de correlación
#Calcular la correlación entre las variables cuantitativas

round(
  cor(select(variables_modelo, precio_medio_anual, renta_miles,
             variacion_poblacion, hipotecas_por_1000)),
  2
)

#4. Estimación de los modelos de regresión

#4.1. Modelo 1: renta media del hogar
#Estimar el modelo que incluye únicamente la renta como variable explicativa
modelo_1 <- lm(precio_medio_anual ~ renta_miles, data = variables_modelo)
summary(modelo_1)

#4.2. Modelo 2: renta media y variación de la población
#Incorporar la variación de la población al modelo anterior
modelo_2 <- lm(precio_medio_anual ~ renta_miles + variacion_poblacion,
               data = variables_modelo)
summary(modelo_2)

#4.3. Modelo 3: renta media, variación de la población y actividad hipotecaria
#Añadir la actividad hipotecaria como tercera variable explicativa
modelo_3 <- lm(precio_medio_anual ~ renta_miles + variacion_poblacion +
                 hipotecas_por_1000, data = variables_modelo)
summary(modelo_3)

#5. Comparación de los modelos

#5.1. Comparación del R², R² ajustado y error estándar residual
#Reunir los principales indicadores de ajuste de los tres modelos
data.frame(
  Modelo = c("Modelo 1", "Modelo 2", "Modelo 3"),
  R2 = sapply(list(modelo_1, modelo_2, modelo_3),
              function(x) summary(x)$r.squared),
  R2_ajustado = sapply(list(modelo_1, modelo_2, modelo_3),
                       function(x) summary(x)$adj.r.squared),
  Error_estandar = sapply(list(modelo_1, modelo_2, modelo_3), sigma)
)

#5.2. Comparación de los modelos mediante ANOVA
#Contrastar la mejora del ajuste al incorporar nuevas variables
anova(modelo_1, modelo_2)
anova(modelo_2, modelo_3)

#6. Diagnóstico gráfico del Modelo 3
#Obtener los residuos del modelo para el gráfico Q-Q
datos_diagnostico <- data.frame(
  residuos = residuals(modelo_3)
)

#6.1. Gráfico Q-Q de los residuos
#Comprobar si los residuos se aproximan a una distribución normal
grafico_qq <- ggplot(datos_diagnostico, aes(sample = residuos)) +
  stat_qq(color = "#4472C4", size = 2) +
  stat_qq_line(color = "black") +
  labs(title = "Gráfico Q-Q de los residuos",
       x = "Cuantiles teóricos", y = "Cuantiles de los residuos") +
  tema_grafico()

grafico_qq

#7. Comprobación de la multicolinealidad
#Calcular los factores de inflación de la varianza (VIF)
vif(modelo_3)

#8. Aplicación del modelo: estimación para todos los territorios

#8.1. Cálculo del precio estimado para todos los territorios
precios_estimados <- predict(
  modelo_3,
  newdata = variables_modelo
)

#8.2. Comparación de los precios observados y estimados
resultados_provincias <- data.frame(
  Provincia = variables_modelo$provincia,
  Precio_observado = variables_modelo$precio_medio_anual,
  Precio_estimado = as.numeric(precios_estimados),
  Diferencia = variables_modelo$precio_medio_anual -
    as.numeric(precios_estimados)
)

#8.3. Ordenación y redondeo de los resultados
resultados_provincias <- resultados_provincias %>%
  arrange(Provincia) %>%
  mutate(
    Precio_observado = round(Precio_observado, 2),
    Precio_estimado = round(Precio_estimado, 2),
    Diferencia = round(Diferencia, 2)
  )

resultados_provincias

#9. Aplicación del modelo al caso de Madrid

#9.1. Selección de los resultados correspondientes a Madrid
resultado_madrid <- resultados_provincias %>%
  filter(Provincia == "Madrid")

resultado_madrid
