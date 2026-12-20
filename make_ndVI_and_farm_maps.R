# MSc GIS exam support: NDVI maps and GPS farm boundary
# Outputs: maps/ndvi_ntcheu_1990.png, maps/ndvi_ntcheu_2025.png,
#          maps/ndvi_change_1990_2025.png, maps/farm_boundary.png,
#          maps/ndvi_summary.csv
#
# Required packages (install once in R if missing):
# install.packages(c("terra", "sf"))

# ---- 1. Paths and packages ----
input_dir <- "data"
output_dir <- "results"
dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)

if (!requireNamespace("terra", quietly = TRUE) || !requireNamespace("sf", quietly = TRUE)) {
  stop('Install the required packages first: install.packages(c("terra", "sf"))')
}
library(terra)
library(sf)

f1990 <- file.path(input_dir, "NDVI_1990_clipped.tif")
f2025 <- file.path(input_dir, "NDVI_2025_clipped.tif")
boundary_file <- file.path(input_dir, "Ntcheu_boundary.shp")
stopifnot(file.exists(f1990), file.exists(f2025), file.exists(boundary_file))

# ---- 2. Read data and align both rasters ----
ndvi1990 <- rast(f1990)
ndvi2025 <- rast(f2025)
ntcheu <- vect(boundary_file)

# Malawi is in UTM zone 36S. This projected CRS gives metre units for mapping.
# Verify this against the raster/GPS metadata if these data came from another CRS.
map_crs <- "EPSG:32736"
ntcheu_m <- project(ntcheu, map_crs)
r1990_m <- project(ndvi1990, map_crs, method = "bilinear")
# Put 2025 on the exact 1990 grid before cell-by-cell change calculation.
r2025_m <- project(ndvi2025, r1990_m, method = "bilinear")

# Crop then mask to Ntcheu. Values outside the district become NA.
r1990_nt <- mask(crop(r1990_m, ntcheu_m), ntcheu_m)
r2025_nt <- mask(crop(r2025_m, ntcheu_m), ntcheu_m)

# NDVI change is 2025 minus 1990. Positive means an increase in NDVI;
# negative means a decrease. This is a change in index, not automatically
# proof of ecological improvement or degradation.
ndvi_change <- r2025_nt - r1990_nt

# ---- 3. Map helper: raster, boundary, north arrow, scale bar and source ----
add_map_elements <- function(x, boundary, source_line, scale_km = 5) {
  plot(boundary, add = TRUE, border = "#202020", lwd = 1.1)
  e <- ext(x)
  dx <- e[2] - e[1]
  dy <- e[4] - e[3]
  # North arrow in the upper right of the map frame.
  ax <- e[2] - 0.08 * dx
  ay <- e[4] - 0.11 * dy
  arrows(ax, ay - 0.045 * dy, ax, ay + 0.035 * dy,
         length = 0.09, lwd = 2, col = "black")
  text(ax, ay + 0.055 * dy, "N", font = 2, cex = 0.9)
  # Scale bar in projected metres, with alternating black/white segments.
  bar_len <- scale_km * 1000
  bx <- e[1] + 0.07 * dx
  by <- e[3] + 0.07 * dy
  segments(bx, by, bx + bar_len, by, lwd = 4, col = "black")
  segments(bx, by, bx + bar_len / 2, by, lwd = 4, col = "white")
  segments(bx, by - 0.008 * dy, bx, by + 0.008 * dy, lwd = 1.2)
  segments(bx + bar_len, by - 0.008 * dy, bx + bar_len, by + 0.008 * dy, lwd = 1.2)
  text(bx + bar_len / 2, by + 0.025 * dy, paste0(scale_km, " km"), cex = 0.8)

}

ndvi_cols <- hcl.colors(100, "YlGn", rev = FALSE)

save_ndvi_map <- function(x, title, filename, source_line) {
  png(filename, width = 2400, height = 1900, res = 250)
  par(mar = c(5.3, 4.1, 6.2, 6.2), xaxs = "i", yaxs = "i")
  plot(x, main = title, col = ndvi_cols, range = c(0, 1), axes = TRUE,
       plg = list(title = "NDVI", cex = 0.9), cex.main = 1.15,
       xlab = "Easting (m)", ylab = "Northing (m)")
  add_map_elements(x, ntcheu_m, source_line)
  dev.off()
}

save_ndvi_map(r1990_nt, "NDVI in Ntcheu District, 1990",
              file.path(output_dir, "ndvi_ntcheu_1990.png"),
              "Source: supplied NDVI_1990_clipped.tif; boundary: Ntcheu_boundary.shp. CRS: WGS 84 / UTM zone 36S.")
save_ndvi_map(r2025_nt, "NDVI in Ntcheu District, 2025",
              file.path(output_dir, "ndvi_ntcheu_2025.png"),
              "Source: supplied NDVI_2025_clipped.tif; boundary: Ntcheu_boundary.shp. CRS: WGS 84 / UTM zone 36S.")

# Diverging map centered on zero so increases and decreases are easy to compare.
lim <- global(abs(ndvi_change), "max", na.rm = TRUE)[1, 1]
if (!is.finite(lim) || lim == 0) lim <- 0.01
change_cols <- colorRampPalette(c("#b2182b", "#ef8a62", "#f7f7f7", "#67a9cf", "#2166ac"))(100)
png(file.path(output_dir, "ndvi_change_1990_2025.png"), width = 2400, height = 1900, res = 250)
par(mar = c(5.3, 4.1, 6.2, 6.2), xaxs = "i", yaxs = "i")
plot(ndvi_change, main = "NDVI change in Ntcheu (2025 minus 1990)",
     col = change_cols, range = c(-lim, lim), axes = TRUE,
     plg = list(title = "", cex = 0.85), cex.main = 1.1,
     xlab = "Easting (m)", ylab = "Northing (m)")
add_map_elements(ndvi_change, ntcheu_m,
  "Blue = NDVI increase; red = decrease. Source: supplied NDVI rasters. CRS: WGS 84 / UTM zone 36S.")
dev.off()

# ---- 4. Summaries for the written answer ----
summary <- data.frame(
  year = c(1990, 2025),
  mean_ndvi = c(global(r1990_nt, "mean", na.rm = TRUE)[1, 1],
                global(r2025_nt, "mean", na.rm = TRUE)[1, 1]),
  median_ndvi = c(global(r1990_nt, fun = stats::median, na.rm = TRUE)[1, 1],
                  global(r2025_nt, fun = stats::median, na.rm = TRUE)[1, 1]),
  min_ndvi = c(global(r1990_nt, "min", na.rm = TRUE)[1, 1],
               global(r2025_nt, "min", na.rm = TRUE)[1, 1]),
  max_ndvi = c(global(r1990_nt, "max", na.rm = TRUE)[1, 1],
               global(r2025_nt, "max", na.rm = TRUE)[1, 1])
)
write.csv(summary, file.path(output_dir, "ndvi_summary.csv"), row.names = FALSE)
print(summary)
cat("Mean cell-wise NDVI change (2025 minus 1990):",
    global(ndvi_change, "mean", na.rm = TRUE)[1, 1], "\n")

# ---- 5. Farm boundary map from the examination coordinates ----
# The table does not state its coordinate reference system. The code assumes
# WGS 84 / UTM zone 36S (EPSG:32736), appropriate for Malawi projected metres;
# confirm from the GPS metadata before using the mapped area or coordinates.
farm_xy <- data.frame(
  point = c("A", "B", "C", "D", "E"),
  easting = c(565298, 565379, 565392, 565345, 565309),
  northing = c(8455155, 8455181, 8455266, 8455258, 8455241)
)
farm_points <- st_as_sf(farm_xy, coords = c("easting", "northing"), crs = 32736)
farm_ring <- rbind(st_coordinates(farm_points), st_coordinates(farm_points)[1, ])
farm <- st_sf(name = "Farm", geometry = st_sfc(st_polygon(list(farm_ring)), crs = 32736))
farm_area_ha <- as.numeric(st_area(farm)) / 10000

png(file.path(output_dir, "farm_boundary.png"), width = 2000, height = 1700, res = 250)
par(mar = c(7.0, 4.2, 3.6, 1.2), xaxs = "i", yaxs = "i")
e <- st_bbox(farm)
plot(st_geometry(farm), xlim = c(e["xmin"] - 0.12 * (e["xmax"] - e["xmin"]), e["xmax"] + 0.12 * (e["xmax"] - e["xmin"])), ylim = c(e["ymin"] - 0.12 * (e["ymax"] - e["ymin"]), e["ymax"] + 0.12 * (e["ymax"] - e["ymin"])), col = "#d9edc2", border = "#245c2a", lwd = 2,
     main = "GPS Surveyed Farm Boundary", axes = TRUE,
     xlab = "Easting (m)", ylab = "Northing (m)")
coords <- st_coordinates(farm_points)
points(coords[, 1], coords[, 2], pch = 21, bg = "#fdae61", cex = 1.2)
text(coords[, 1], coords[, 2], labels = farm_xy$point, pos = 3, cex = 0.85)
dx <- e["xmax"] - e["xmin"]; dy <- e["ymax"] - e["ymin"]
ax <- e["xmax"] - 0.10 * dx; ay <- e["ymax"] - 0.12 * dy
arrows(ax, ay - 0.07 * dy, ax, ay + 0.05 * dy, length = 0.1, lwd = 2)
text(ax, ay + 0.08 * dy, "N", font = 2)
bar_len <- 10 # metres; farm extents are only about 100 m across
bx <- e["xmin"] + 0.08 * dx; by <- e["ymin"] + 0.08 * dy
segments(bx, by, bx + bar_len, by, lwd = 4)
segments(bx, by - 0.015 * dy, bx, by + 0.015 * dy, lwd = 1.2)
segments(bx + bar_len, by - 0.015 * dy, bx + bar_len, by + 0.015 * dy, lwd = 1.2)
text(bx + bar_len / 2, by + 0.05 * dy, "10 m", cex = 0.8)
legend("topright", legend = c("Farm boundary", "GPS vertices"),
       fill = c("#d9edc2", NA), border = c("#245c2a", NA),
       pch = c(NA, 21), pt.bg = c(NA, "#fdae61"), bty = "n", cex = 0.85)
mtext(paste0("Area: ", round(farm_area_ha, 2), " ha | CRS assumed: WGS 84 / UTM zone 36S (EPSG:32736)"),
      side = 1, line = 5.1, adj = 0, cex = 0.7)
dev.off()

cat("\nWritten maps and summary table to:", output_dir, "\n")










