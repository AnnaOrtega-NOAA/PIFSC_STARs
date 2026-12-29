# ==============================================================================
# R/add_cover_page.R
# Quarto post-render script: inserts the cover photograph and caption on Page 1
# (directly beneath the title, authors, and date, and before the Preface) so
# Quarto's book-assembly filter cannot pull it into the Preface on Page 2.
# ==============================================================================

suppressPackageStartupMessages({
  library(officer)
})

cover_candidates <- c(
  "../figures/cover_leatherback.jpg",
  "../figures/cover_leatherback.jpeg",
  "../figures/cover_leatherback.png",
  "../figures/cover.jpg",
  "../figures/cover.png"
)
cover_file <- cover_candidates[file.exists(cover_candidates)][1]

if (is.na(cover_file)) {
  message("No cover image found in figures/; skipping cover page insertion.")
  quit(save = "no", status = 0)
}

docx_files <- list.files("_book", pattern = "\\.docx$", full.names = TRUE)
if (length(docx_files) == 0L) {
  stop("No rendered .docx file found in _book/.")
}
docx_path <- docx_files[1]

# Preserve native aspect ratio at 5.2 in width if jpeg/png packages are available
w_in <- 5.2
h_in <- 3.47
ext <- tolower(tools::file_ext(cover_file))
if (ext %in% c("jpg", "jpeg") && requireNamespace("jpeg", quietly = TRUE)) {
  dims <- dim(jpeg::readJPEG(cover_file, native = TRUE))
  h_in <- w_in * (dims[1] / dims[2])
} else if (ext == "png" && requireNamespace("png", quietly = TRUE)) {
  dims <- dim(png::readPNG(cover_file, native = TRUE))
  h_in <- w_in * (dims[1] / dims[2])
}

doc <- officer::read_docx(docx_path)
doc <- officer::cursor_reach(doc, keyword = "^Preface$")
doc <- officer::body_add_img(doc, src = cover_file, width = w_in, height = h_in, pos = "before")
doc <- officer::body_add_par(
  doc,
  "Cover photograph: West Pacific leatherback turtle (Dermochelys coriacea) swimming in waters near the Kei Islands, Indonesia. Photo: Nick Austin.",
  style = "Normal",
  pos = "after"
)

print(doc, target = docx_path)
message("Inserted cover image on Page 1 of: ", docx_path)
