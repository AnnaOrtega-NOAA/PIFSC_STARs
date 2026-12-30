# Post-render hook: inserts cover photo only when a .docx output exists in _book/
docx_files <- list.files("_book", pattern = "\\.docx$", full.names = TRUE)
if (length(docx_files) == 0L) quit(save = "no", status = 0)
cover_candidates <- c("figures/cover.jpg", "figures/cover.jpeg", "figures/cover.png")
cover_file <- cover_candidates[file.exists(cover_candidates)][1]
if (is.na(cover_file)) {
  message("No cover image found in figures/; skipping cover page insertion.")
  quit(save = "no", status = 0)
}
