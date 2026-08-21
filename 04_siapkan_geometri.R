
library(sf)

# Sesuaikan dengan lokasi repo Anda
PATH_REPO <- "C:/SEMPRO/sesar-lembang-hazard-data"
setwd(PATH_REPO)

BUFFER_KM <- 25

trace_tab <- read.csv("data/sesar_lembang_trace.csv", check.names = FALSE)
nm <- names(trace_tab)
cat("Kolom yang tersedia:", paste(nm, collapse = ", "), "\n")

i_lon <- grep("^lon|^bujur", nm, ignore.case = TRUE)
i_lat <- grep("^lat|^lintang", nm, ignore.case = TRUE)

if (length(i_lon) && length(i_lat)) {
  koor <- as.matrix(trace_tab[, c(nm[i_lon[1]], nm[i_lat[1]])])
  crs_asal <- 4326
  cat("Trace sudah dalam derajat.\n")
} else {
  # Urutkan dulu kalau ada indeks vertex, supaya garisnya tidak zig-zag
  if ("vertex_ind" %in% nm) trace_tab <- trace_tab[order(trace_tab$vertex_ind), ]
  koor <- as.matrix(trace_tab[, c("X", "Y")])
  crs_asal <- 32748          # UTM Zone 48S, satuan meter
  cat("Trace dalam UTM 48S, akan dikonversi.\n")
}

garis <- st_sfc(st_linestring(koor), crs = crs_asal)


# ---------------------------------------------------------------------
# 2 | Simpan trace sebagai lon/lat
# ---------------------------------------------------------------------
garis_wgs <- st_transform(garis, 4326)
xy <- st_coordinates(garis_wgs)

trace_out <- data.frame(lon = xy[, "X"], lat = xy[, "Y"])
write.csv(trace_out, "data/trace_lonlat.csv", row.names = FALSE)

cat("\ntrace_lonlat.csv tersimpan:", nrow(trace_out), "titik\n")
cat("  rentang bujur :", round(range(trace_out$lon), 4), "\n")
cat("  rentang lintang:", round(range(trace_out$lat), 4), "\n")


# ---------------------------------------------------------------------
# 3 | Hitung dan simpan poligon buffer
# ---------------------------------------------------------------------
# Buffer WAJIB dihitung dalam CRS bersatuan meter. Kalau dilakukan
# pada CRS derajat, angka 25000 diartikan sebagai 25.000 derajat.
buffer_wgs <- garis |>
  st_transform(32748) |>
  st_buffer(BUFFER_KM * 1000) |>
  st_transform(4326)

st_write(st_sf(geometry = buffer_wgs),
         "data/buffer_25km.geojson",
         driver = "GeoJSON", delete_dsn = TRUE, quiet = TRUE)

cat("buffer_25km.geojson tersimpan\n")
cat("  luas:", round(as.numeric(st_area(st_transform(buffer_wgs, 32748))) / 1e6, 1),
    "km persegi\n")


# ---------------------------------------------------------------------
# 4 | Ringkas basemap kabupaten agar file lebih kecil
# ---------------------------------------------------------------------
# Aplikasi hanya perlu garis batas, bukan detail penuh. Penyederhanaan
# memperkecil file sehingga peta lebih cepat dimuat di browser.
if (file.exists("data/jabar_kabupaten.geojson")) {
  kab <- st_read("data/jabar_kabupaten.geojson", quiet = TRUE)
  ukuran_awal <- file.size("data/jabar_kabupaten.geojson") / 1024
  
  kab_kecil <- st_simplify(kab, dTolerance = 0.002, preserveTopology = TRUE)
  st_write(kab_kecil, "data/jabar_kabupaten_ringkas.geojson",
           driver = "GeoJSON", delete_dsn = TRUE, quiet = TRUE)
  
  ukuran_akhir <- file.size("data/jabar_kabupaten_ringkas.geojson") / 1024
  cat("jabar_kabupaten_ringkas.geojson tersimpan\n")
  cat("  ", round(ukuran_awal), "KB menjadi", round(ukuran_akhir), "KB\n")
} else {
  cat("jabar_kabupaten.geojson tidak ditemukan, dilewati.\n")
}


cat("\nSelesai. Commit dan push file baru di folder data/, lalu deploy ulang.\n")
