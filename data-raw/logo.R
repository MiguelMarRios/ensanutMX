# Logo: pirámide de edades de la ENSANUT 2022, hecha con el propio paquete. Uso: Rscript logo.R
suppressPackageStartupMessages({library(ggplot2); library(sf); library(ensanutMX)}); options(ensanutMX.carpeta = "trabajo/ens/cache")
systemfonts::register_font("Franklin", plain = "../data-raw/LibreFranklin-Bold.ttf")
hexagono <- function(r = 1) { a <- pi / 180 * c(30, 90, 150, 210, 270, 330, 30); st_polygon(list(r * cbind(cos(a), sin(a)))) }
caja <- function(x0, y0, x1, y1) st_polygon(list(cbind(c(x0, x1, x1, x0, x0), c(y0, y0, y1, y1, y0))))
corte <- -0.45; ventana <- st_sfc(st_intersection(hexagono(), caja(-1, corte, 1, 1))); base <- st_sfc(st_intersection(hexagono(), caja(-1, -1, 1, corte)))
p <- leer_ensanut(2022, "integrantes", mensajes = FALSE)
g <- cut(as.numeric(p$edad), c(seq(0, 80, 5), 130), right = FALSE); t <- tapply(p$ponde_f, list(g, p$sexo), sum); t <- t / max(t) * 0.62
alto <- 1.12 / nrow(t); y <- corte + 0.06 + alto * (seq_len(nrow(t)) - 1)
bar <- function(j, s) st_sfc(lapply(seq_len(nrow(t)), function(i) caja(min(0, s * t[i, j]) + (s > 0) * 0.012, y[i], max(0, s * t[i, j]) - (s < 0) * 0.012, y[i] + alto * 0.8)))
q <- ggplot() + geom_sf(data = ventana, fill = "#F7F1E8", colour = NA) + geom_sf(data = bar(1, -1), fill = "#D19A5B", colour = NA) + geom_sf(data = bar(2, 1), fill = "#A54A38", colour = NA) +
  geom_sf(data = base, fill = "#5E241B", colour = NA) + geom_sf(data = st_sfc(st_difference(hexagono(), hexagono(0.955))), fill = "#5E241B", colour = NA) +
  annotate("text", x = 0, y = -0.58, label = "ensanutMX", family = "Franklin", colour = "white", size = 4.3) +
  coord_sf(xlim = c(-0.87, 0.87), ylim = c(-1, 1), expand = FALSE, datum = NA) + theme_void()
ggsave("../man/figures/logo.png", q, device = ragg::agg_png, width = 1.74, height = 2, dpi = 600, bg = "transparent")
