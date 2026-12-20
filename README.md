# Ntcheu NDVI and Farm Mapping

APA-style GIS report and R workflow for comparing NDVI in Ntcheu District in 1990 and 2025, plus a GPS farm boundary map.

## Files

- `Ntcheu_NDVI_and_Farm_Mapping_APA_Report.docx` — individual MSc report with figures and APA references
- `make_ndVI_and_farm_maps.R` — R script using `terra` and `sf`
- `NDVI_1990_clipped.tif` and `NDVI_2025_clipped.tif` — supplied NDVI rasters; matching `.aux.xml` metadata files are included
- `ndvi_ntcheu_1990.png`, `ndvi_ntcheu_2025.png`, and `ndvi_change_1990_2025.png` — NDVI maps
- `farm_boundary.png` — map of the GPS farm points
- `ndvi_summary.csv` — summary statistics

## Run the analysis

Install the required R packages once:

```r
install.packages(c("terra", "sf"))
```

Create a `data` folder in the repository root. Move or copy both NDVI TIFF files into it, and add the Ntcheu district boundary shapefile with its companion `.shx`, `.dbf`, and `.prj` files. Name the boundary file `Ntcheu_boundary.shp`.

Then run from the repository root:

```r
source("make_ndVI_and_farm_maps.R")
```

The script writes updated maps and `ndvi_summary.csv` into a `results` folder. The district boundary was not supplied with this project, so it must be added before the full NDVI workflow can run.

## Summary

After reprojection, alignment, and masking to Ntcheu District, mean NDVI was 0.336 in 1990 and 0.397 in 2025. Mean cell-wise change (2025 minus 1990) was +0.061. These are descriptive index changes; they do not by themselves establish the cause or ecological meaning of the change.

The farm map assumes WGS 84 / UTM zone 36S (EPSG:32736). Confirm the GPS coordinate reference system before relying on its mapped area or location.

## NDVI definition

NDVI = (NIR − Red) / (NIR + Red), where NIR is near-infrared reflectance. See the [USGS Landsat NDVI guide](https://www.usgs.gov/landsat-missions/landsat-normalized-difference-vegetation-index).
