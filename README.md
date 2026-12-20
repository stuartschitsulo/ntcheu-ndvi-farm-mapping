# Ntcheu NDVI and Farm Mapping

APA-style GIS report and R workflow for comparing NDVI in Ntcheu District (1990 and 2025) and mapping a farm boundary from GPS points.

## Contents

- `report/` — APA-style Word report with four figures
- `scripts/` — R workflow using `terra` and `sf`
- `figures/` — maps of NDVI in 1990 and 2025, NDVI change, and the GPS farm boundary
- `results/` — NDVI summary statistics
- `data/` — supplied NDVI GeoTIFF rasters and auxiliary XML metadata; add the Ntcheu district boundary shapefile and companion files to rerun district masking

## Run the analysis

Install the required R packages once:

```r
install.packages(c("terra", "sf"))
```

From this repository's root directory, put the following files in `data/`:

- `NDVI_1990_clipped.tif`
- `NDVI_2025_clipped.tif`
- `Ntcheu_boundary.shp` and its companion `.shx`, `.dbf`, and `.prj` files

Then run:

```r
source("scripts/make_ndvi_and_farm_maps.R")
```

The script writes the maps to `results/` and refreshes `results/ndvi_summary.csv`.

## Summary

After reprojection, alignment, and masking to Ntcheu District, mean NDVI was 0.336 in 1990 and 0.397 in 2025. Mean cell-wise change (2025 minus 1990) was +0.061. These are descriptive index changes; they do not by themselves establish the cause or ecological meaning of the change.

The farm map assumes WGS 84 / UTM zone 36S (EPSG:32736). Confirm the GPS coordinate reference system before relying on its mapped area or location.

## NDVI definition

NDVI = (NIR − Red) / (NIR + Red), where NIR is near-infrared reflectance. See the [USGS Landsat NDVI guide](https://www.usgs.gov/landsat-missions/landsat-normalized-difference-vegetation-index).

