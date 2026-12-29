suppressPackageStartupMessages(library(officer))
cover_candidates <- c("../figures/cover_loggerhead.jpg", "../figures/cover_loggerhead.jpeg", "../figures/cover_loggerhead.png")
cover_file <- cover_candidates[file.exists(cover_candidates)][1]
if (is.na(cover_file)) { message("No loggerhead cover image found; skipping."); quit(save = "no", status = 0) }
docx_path <- list.files("_book", pattern = "\\.docx$", full.names = TRUE)[1]
doc <- officer::read_docx(docx_path)
doc <- officer::cursor_reach(doc, keyword = "^Preface$")
doc <- officer::body_add_img(doc, src = cover_file, width = 5.2, height = 3.47, pos = "before")
doc <- officer::body_add_par(doc, "Cover photograph: North Pacific loggerhead turtle (Caretta caretta).", style = "Normal", pos = "after")
print(doc, target = docx_path)
