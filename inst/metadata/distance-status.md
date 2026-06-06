# Distance status

Full origin-destination distance tables are not currently included in
`debiasRdata`.

For LAD-level examples, `debiasRdata` now supplies `lad_centroids`, a real ONS
coordinate table for LAD December 2021 areas. `debiasR` can compute selected
LAD origin-destination distances from these centroids at example-load time.

For MSOA-level examples, `debiasRdata` now supplies `msoa_centroids`.
`debiasR` can compute selected MSOA origin-destination distances from these
centroids at example-load time.

No synthetic or placeholder full OD distance table has been created.

A future full distance table, if needed, should use this schema:

- `origin`: character
- `destination`: character
- `distance_km`: numeric, non-negative
