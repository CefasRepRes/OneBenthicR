# OneBenthicR

**OneBenthicR** is an R package providing an interface to the OneBenthic data platform developed
at Cefas. OneBenthic brings together marine benthic data from government, industry
and academic surveys, standardising sampling information and harmonising taxonomy
to support analysis across surveys. The platform principally covers the UK
continental shelf and adjacent north-west European seas, with its grab/core
macrofaunal and sediment component currently the most developed.

OneBenthicR wraps the public **OneBenthic API** endpoints, allowing users to retrieve
benthic datasets, data formatted for use with OneBenthic analytical tools,
and derived spatial products and layers directly into R without constructing
HTTP requests themselves. These include macrofaunal, sediment, biological-traits
and non-native species data; data used by the Faunal Cluster ID and sediment
M-test tools; modelled spatial layers; and marine aggregate PIZ/SIZ polygons.

The package is intended for users who want to incorporate OneBenthic
data and products into reproducible R workflows. Interactive access to
OneBenthic data, products and analytical tools, together with information on
the available APIs, is provided through the
[OneBenthic Portal](https://rconnect.cefas.co.uk/onebenthic_portal/).

## Installation

```r
# install.packages("remotes")
remotes::install_github("CefasRepRes/OneBenthicR")
```

`force = TRUE` ensures the selected local source is installed. Restart your
R session first if the package is currently loaded (`Session > Restart R`
in RStudio).


## Covered endpoints

Individually checking each endpoint's live Swagger docs revealed **four
distinct URL conventions** - see `?OneBenthicR` for full details of
Patterns A-D referenced below. All ten endpoints are now confirmed.

| # | Function(s) | Pattern |
|---|---|---|
| 1 | `ob_community_data()`, `ob_community_data_bulk()` | A: with_filters/no_filters pair |
| 2 | `ob_taxon_data()` | B: single bare path, AphiaID required |
| 3 | `ob_sediment_data()`, `ob_sediment_data_bulk()` | B: single bare path, `year` required |
| 4 | `ob_mcz_data()` | B: single bare path, `year` required |
| 5 | `ob_faunalclusterid_data()` | B: single bare path, `survey_name` required (array) |
| 6 | `ob_mtest_data()` | B: single bare path, `survey_name` required (scalar only) |
| 7 | `ob_nonnative_taxa()` | B: single bare path |
| 8 | `ob_traits_data()` | C: fixed path, zero parameters |
| 9 | `ob_list_rasters()`, `ob_download_raster()`, `ob_download_raster_metadata()` | D: named multi-route service |
| 10 | `ob_aggregate_areas()`, `ob_piz()`, `ob_siz()`, `ob_piz_siz()` | D: named multi-route service |

Run `ob_list_apis()` at any time for this table plus a live link to each
endpoint's Swagger documentation.

## Quick start

Examples are in API order (API-1 to API-10).

```r
library(OneBenthicR)

# API-1: Community data (has an unfiltered mode - see bulk section below)
comm <- ob_community_data(year = 2000:2005, sieve_size = 1)

# API-2: Taxon data, filtered by WoRMS AphiaID (required)
# 130867 = Sabellaria spinulosa
taxon <- ob_taxon_data(in_valid_aphiaid = 130867)

# API-3: Sediment data (year is required, no unfiltered mode)
sed <- ob_sediment_data(year = 2000:2005)

# API-4: MCZ macrofaunal data (year is required)
mcz <- ob_mcz_data(in_year = 2014:2019)

# API-5: Faunal Cluster ID Tool data, filtered by survey (accepts several)
fc <- ob_faunalclusterid_data(
  survey_name = c("POSEIDON Lot 1 North Sea", "Farnes East MCZ 2014")
)

# API-6: M-test Tool data, filtered by survey (one at a time only)
mt <- ob_mtest_data(
  survey_name = "South Coast Regional Seabed Monitoring Programme 2022"
)

# API-7: UK priority non-native taxa, optionally filtered by year
nns <- ob_nonnative_taxa(year = 2001)

# API-8: Traits data - always the full table, filter afterwards
traits <- ob_traits_data()
dplyr::filter(traits, validname == "Nephtys hombergii")

# API-9: Spatial layers
ob_list_rasters()
biodiv <- ob_download_raster("bolam_et_al_2023_response_traits_model")
legend <- ob_download_raster_metadata()  # CSV legend/colour codes
terra::plot(biodiv)

# API-10: Marine aggregate PIZ/SIZ polygons
areas <- ob_aggregate_areas()   # one row per area; pass values exactly as returned
zones <- ob_piz_siz(area_number = "106/3")
zones$piz; zones$siz
```

For APIs 2, 3 and 4 you can use either the friendly argument names
(`aphia_id =`, `year =`) or the API's own parameter names
(`in_valid_aphiaid =`, `in_year =`) - they are equivalent.


## Bulk / unfiltered pulls: use the `_bulk()` functions

**Do not** call `ob_community_data()` with no filters for a large pull
(e.g. the whole dataset, or many decades of years). This routes to
`API-1_no_filters`, which has been confirmed to return an **HTTP 504
Gateway Time-out from the Azure Application Gateway** sitting in front of
Posit Connect. This is an upstream infrastructure limit - **raising the
`timeout` argument does nothing to fix it**, because the failure happens
before your request even reaches the OneBenthic Plumber API.

Instead, use the chunked bulk helpers, which loop over year ranges via
the working filtered path and stitch the results together:

```r
comm_all <- ob_community_data_bulk()                       # chunked in groups of 5 years
comm_recent <- ob_community_data_bulk(years = 2015:2025, chunk_size = 3)
sed_all <- ob_sediment_data_bulk()
```

Progress is shown as chunks complete, and any chunk that still fails is
skipped with a warning rather than aborting the whole pull.


## Worked example: assigning samples to spatial zones

```r
library(dplyr)
library(sf)

comm <- ob_community_data_bulk(years = 2000:2025, sieve_size = 1)

comm_sf <- st_as_sf(comm, coords = c("longitude_dd_wgs84", "latitude_dd_wgs84"), crs = 4326)
zones <- ob_piz_siz(area_number = "106/3")

st_join(comm_sf, zones$piz, join = st_within)
```

## Acknowledgements

OneBenthicR was inspired by the earlier [onebenthic](https://github.com/ConnorPeach/onebenthic) package, developed by Connor Peach as part of his PhD research, which also used the OneBenthic APIs. We are grateful for his work in showing what an R interface to OneBenthic could offer.

## Licence

OneBenthicR software is © Crown copyright 2026 and is licensed under the Open Government Licence v3.0.

Data licensing: Data accessed through OneBenthicR are not necessarily covered by the software licence. Individual datasets may be subject to separate licensing and attribution requirements, including the Open Government Licence, Creative Commons licences, or other terms specified by the original data provider. Users should consult the licensing information associated with each dataset.
