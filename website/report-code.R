report_code <- function(...) {
  lines <- readLines("../report.qmd")
  snippets <- lapply(c(...), function(label) {
    start <- which(lines == paste0("```{r ", label, "}"))
    stopifnot(length(start) == 1L)
    end <- start + match("```", lines[-seq_len(start)])
    stopifnot(!is.na(end), end > start + 1L)
    paste(lines[seq.int(start + 1L, end - 1L)], collapse = "\n")
  })
  code <- paste(snippets, collapse = "\n\n")
  knitr::asis_output(paste(c("", "<details>", "<summary>R code</summary>", "",
                            "```r", code, "```", "", "</details>", ""), collapse = "\n"))
}
