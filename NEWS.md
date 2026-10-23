# OneBenthicR 0.1.0

## Initial release

- Provides R wrappers for the ten OneBenthicAPI services published through
  the OneBenthic Portal.
- Includes community, taxon occurrence, sediment, Marine Conservation Zone,
  Faunal Cluster ID, M-test, non-native taxa, biological traits, spatial
  raster, and marine aggregate PIZ/SIZ functions.
- Supports the endpoint-specific URL structures confirmed for APIs 1-10:
  with/no-filter pairs, single parameterised paths, a fixed no-filter path,
  and named multi-route services.
- Provides `ob_community_data_bulk()` and `ob_sediment_data_bulk()` for
  chunked year-based retrieval, reducing the risk of upstream gateway
  timeouts on large requests.
- Parses JSON, CSV, GeoJSON and GeoTIFF responses into tibbles, `sf`
  objects, `SpatRaster` objects or files, as appropriate.
- Includes endpoint discovery with `ob_list_apis()` and live documentation
  links with `ob_docs_url()`.
