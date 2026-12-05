library(tidyverse)
library(cluster)

#Configuración de Times New Roman
windowsFonts(TNR = windowsFont("Times New Roman"))

#Cargar la base de datos
datos_modelizacion <- read_csv(
  "data/processed/base_modelizacion.csv"
)

#Seleccionamos las variables
datos_cluster <- datos_modelizacion %>%
  select(
    provincia,
    precio_medio_anual,
    renta_miles,
    variacion_poblacion,
    hipotecas_por_1000
  )

#Guardamos los nombres de los territorios
provincias <- datos_cluster$provincia

#Estandarización de las variables
datos_cluster_st <- datos_cluster %>%
  select(-provincia) %>%
  scale()

#Manhattan + Average
#Calcular la matriz de distancias Manhattan
d2 <- dist(
  datos_cluster_st,
  method = "manhattan"
)

#Aplicar el método Average
clus2 <- hclust(
  d2,
  method = "average"
)

#Comparamos Madrid y Barcelona
datos_ejemplo <- as.data.frame(datos_cluster_st) %>%
  mutate(provincia = datos_cluster$provincia)

madrid <- datos_ejemplo %>%
  filter(provincia == "Madrid") %>%
  select(-provincia)

barcelona <- datos_ejemplo %>%
  filter(provincia == "Barcelona") %>%
  select(-provincia)

#Diferencias absolutas entre las variables estadarizadas de Madrid y Barcelona
comparacion <- data.frame(
  variable = names(madrid),
  Madrid = as.numeric(madrid[1, ]),
  Barcelona = as.numeric(barcelona[1, ]),
  diferencia = abs(as.numeric(madrid[1, ]) -
                     as.numeric(barcelona[1, ]))
)

print(comparacion, digits = 4)

#Distancia Manhattan
sum(comparacion$diferencia)

#Representación del dendrograma
par(
  family = "TNR",
  col = "black",
  col.axis = "black",
  col.lab = "black",
  cex = 0.9,
  mar = c(8, 5, 4, 2)
)

plot(
  clus2,
  main = "Clustering jerárquico: Manhattan + Average",
  xlab = "Territorios",
  ylab = "Distancia",
  sub = "",
  cex = 0.7,
  font.main = 2,
  cex.main = 1.2,
  font.lab = 2,
  font.axis = 1
)

par(family = "")


#Evaluación del número de clusters mediante silueta 
siluetas <- numeric(5)

for (k in 2:6) { #hacemos cortes de 2 a seis grupos
  grupos <- cutree(clus2, k = k)
  sil <- silhouette(grupos, d2)
  siluetas[k - 1] <- mean(sil[, 3])
} #calculamos la silueta media de cada solución

resultados_silueta <- data.frame(
  clusters = 2:6,
  silueta_media = siluetas
)

resultados_silueta

#Dibujamos la silueta media para comparar los cortes del dendograma
grafico_silueta <- ggplot(resultados_silueta,
                          aes(x = clusters, y = silueta_media)) +
  geom_line(color = "#843C50", linewidth = 0.9) +
  geom_point(color = "#843C50", size = 3.5) +
  scale_x_continuous(breaks = 2:6) +
  labs(
    title = "Evaluación del número de clusters",
    subtitle = "Distancia Manhattan y método Average",
    x = "Número de clusters",
    y = "Coeficiente de silueta media"
  ) +
  theme_minimal() +
  theme(
    text = element_text(family = "serif", color = "black"),
    plot.title = element_text(face = "bold", size = 12),
    plot.subtitle = element_text(size = 10, color = "grey40"),
    axis.title.x = element_text(face = "bold", size = 10,
                                margin = margin(t = 30)),
    axis.title.y = element_text(face = "bold", size = 10,
                                margin = margin(r = 30)),
    axis.text.x = element_text(size = 9, margin = margin(t = 10)),
    axis.text.y = element_text(size = 9, margin = margin(r = 10))
  )

grafico_silueta

#Formación de dos clusters
grupos_2 <- cutree(clus2, k = 2)

#Representación del dendrograma con la solución seleccionada
par(
  family = "TNR",
  col = "black",
  col.axis = "black",
  col.lab = "black",
  cex = 0.9,
  mar = c(8, 5, 4, 2)
)

plot(
  clus2,
  main = "Dendrograma jerárquico: solución de dos grupos",
  xlab = "Territorios",
  ylab = "Distancia",
  sub = "",
  cex = 0.7,
  font.main = 2,
  cex.main = 1.2,
  font.lab = 2,
  font.axis = 1
)

rect.hclust(
  clus2,
  k = 2,
  border = c("#843C50", "#4472C4")
)

par(family = "")

datos_cluster_resultados <- datos_cluster %>%
  mutate(cluster = as.factor(grupos_2))

#Tamaño de cada grupo
table(datos_cluster_resultados$cluster)

#Mostramos los territorios que forman cada grupo
datos_cluster_resultados %>%
  arrange(cluster) %>%
  select(provincia, cluster) %>%
  print(n = Inf)

#Caracterización de los clusters
caracteristicas_cluster <- datos_cluster_resultados %>%
  group_by(cluster) %>%
  summarise(
    numero_provincias = n(),
    precio_medio = mean(precio_medio_anual),
    renta_media = mean(renta_miles),
    variacion_poblacion = mean(variacion_poblacion),
    hipotecas_por_1000 = mean(hipotecas_por_1000)
  )

caracteristicas_cluster

#Provincias que forman el cluster 2
datos_cluster_resultados %>%
  filter(cluster == 2) %>%
  arrange(desc(precio_medio_anual)) %>%
  select(
    provincia,
    precio_medio_anual,
    renta_miles,
    variacion_poblacion,
    hipotecas_por_1000
  ) %>%
  print(n = Inf)

#Clustering no jerárquico: gráfico del codo
#Se usan las cuatro variables estandarizadas del análisis jerárquico
set.seed(1234)

n_territorios <- nrow(datos_cluster_st)
SSW <- numeric(15)

#con un solo grupo, la SSW recoge la variación de todos los territorios respecto a la media
SSW[1] <- (n_territorios - 1) * sum(apply(datos_cluster_st, 2, var))

#para cada valor de k probamos 25 arranques
modelos_kmeans <- vector("list", length(SSW))
for (k in 2:15) {
  modelos_kmeans[[k]] <- kmeans(datos_cluster_st, centers = k, nstart = 25)
  SSW[k] <- sum(modelos_kmeans[[k]]$withinss)
}

#reunimos la SSW de cada solución y cuánto baja al añadir un grupo
resultados_codo <- data.frame(
  clusters = 1:15,
  SSW = SSW,
  reduccion_SSW = c(NA, -diff(SSW))
)
print(resultados_codo, digits = 4)

plot(
  1:15, SSW,
  type = "b", pch = 19, col = "#843C50", xaxt = "n",
  main = "Método del codo para K-means",
  xlab = "Número de clusters",
  ylab = "Suma de cuadrados intracluster",
  font.lab = 2,
  family = "TNR"
)
axis(1, at = 1:15, family = "TNR")


#Elegimos el número de grupos para K-means
#Se revisan los tamaños de las soluciones con 2 a 6 grupos
for (k in 2:6) {
  cat("k =", k, "| Tamaños:", sort(modelos_kmeans[[k]]$size), "\n")
}

#El codo es orientativo. Al pasar de 2 a 3 grupos, la SSW baja de
#124,41 a 79,47. El paso de 3 a 4 grupos aporta una reducción menor.
#Con 3 grupos se distinguen perfiles de precio y renta altos, de mayor
#crecimiento demográfico y de precio bajo, con 9, 19 y 24 territorios.
k_kmeans <- 3
clusters_kmeans <- modelos_kmeans[[k_kmeans]]
print(clusters_kmeans$size)
print(clusters_kmeans$withinss)

#Asignamos a cada territorio su grupo de K-means y ordenamos la tabla
resultado_kmeans <- datos_cluster %>%
  mutate(cluster_kmeans = factor(clusters_kmeans$cluster)) %>%
  arrange(cluster_kmeans, provincia)

resultado_kmeans %>%
  select(provincia, cluster_kmeans) %>%
  print(n = Inf)

#calcumos el centro de cada grupo como la media de sus variables estandarizadas
centroides_kmeans_st <- aggregate(
  datos_cluster_st,
  by = list(cluster_kmeans = clusters_kmeans$cluster),
  FUN = mean
)
print(centroides_kmeans_st, digits = 4)

#Volvemos a calcular las medias con las unidades originales
centroides_kmeans_originales <- aggregate(
  select(datos_cluster, -provincia),
  by = list(cluster_kmeans = clusters_kmeans$cluster),
  FUN = mean
)
print(centroides_kmeans_originales, digits = 4)

#Matriz de dispersión y representación mediante ACP
colores_kmeans <- c("#843C50", "#386C73", "#93632B")
pairs(
  datos_cluster_st,
  col = colores_kmeans[clusters_kmeans$cluster], pch = 19,
  main = "Grupos de K-means en las variables estandarizadas"
)

#Los datos ya están estandarizados. El ACP se usa para visualizar los grupos.
acp_kmeans <- prcomp(datos_cluster_st)
print(summary(acp_kmeans))

#Círculo de correlaciones de las variables del ACP
acp_circulo <- acp_kmeans
rownames(acp_circulo$rotation) <- c( #ponemos nombres más claros a las variables en una copia del ACP
  "Precio de la vivienda",
  "Renta por hogar",
  "Variación de la población",
  "Hipotecas por 1.000 habitantes"
)

grafico_circulo <- factoextra::fviz_pca_var(
  acp_circulo,
  axes = c(1, 2),
  col.var = "#843C50",
  repel = TRUE,
  title = "Círculo de correlaciones de las variables"
)

#usamos times new roman
windowsFonts(TNR = windowsFont("Times New Roman"))

grafico_circulo <- grafico_circulo +
  theme(text = element_text(family = "TNR"))

#para aplicar esa tipografía a todo el gráfico
for (i in seq_along(grafico_circulo$layers)) {
  if (inherits(grafico_circulo$layers[[i]]$geom, "GeomTextRepel")) {
    grafico_circulo$layers[[i]]$aes_params$family <- "TNR"
  }
}

print(grafico_circulo)

#Añadimos los nombres de los territorios para que aparezcan en el gráfico
datos_cluster_grafico <- datos_cluster_st
rownames(datos_cluster_grafico) <- provincias

#mostramos en dos dimensiones los grupos que ya habíamos obtenido con K-means
clusplot(
  datos_cluster_grafico, clusters_kmeans$cluster,
  color = TRUE, shade = TRUE, labels = 2, lines = 0,
  main = "Grupos de K-means en las dos primeras componentes",
  sub = ""
)


#Ordenamos los territorios de mayor a menor precio de la vivienda
pc1 <- acp_kmeans$x[, 1]
orden_precio <- order(datos_cluster$precio_medio_anual, decreasing = TRUE)

tabla_acp <- data.frame(
  provincia = provincias[orden_precio],
  precio_medio_anual = datos_cluster$precio_medio_anual[orden_precio],
  PC1 = round(pc1[orden_precio], 2)
)

print(tabla_acp, row.names = FALSE)

#Comparación con Manhattan + Average para el mismo número de grupos
#Con k = 3 en ambos métodos se puede comparar la composición de los grupos.
#Los números de los grupos son etiquetas. Se interpretan los cruces de la tabla.
grupos_average_kmeans <- cutree(clus2, k = k_kmeans)
comparacion_metodos <- data.frame(
  provincia = provincias,
  average = grupos_average_kmeans,
  kmeans = clusters_kmeans$cluster
)

#contamos los territorios de cada cruce 
#consultamos también sus nombres
print(table(Average = comparacion_metodos$average,
            K_means = comparacion_metodos$kmeans))
print(arrange(comparacion_metodos, average, kmeans, provincia), row.names = FALSE)

