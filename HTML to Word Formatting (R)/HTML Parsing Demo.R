# Set up environment
rm(list = ls())

# SET WORKING DIRECTORY TO YOURS
wd <- "C:/GitHub/Portfolio/HTML to Word Formatting (R)"
setwd(wd)

# Load required packages. Install if missing
pkgs <- c("officer", "tidyverse")
missing <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]

if (length(missing) > 0) {
  cat("Missing:", paste(missing, collapse = ", "), "\n")
  if (interactive() && trimws(readline("Press 1 + Enter to install. Press anything else to stop: ")) == "1") {
    install.packages(missing)
  } else {
    stop("Required packages not installed: ", paste(missing, collapse = ", "), call. = FALSE)
  }
}

invisible(lapply(pkgs, library, character.only = TRUE))

# Source HTML parsing function
source("HTML Parsing Function.R")

# Sample texts to parse and format
sample1 <- paste0(
  "This is a plain text sample. This is a formatted text sample that contains ",
  "<b>bold</b>, ",
  "<i>italic</i>, ",
  "<u>underlined</u>, ",
  "<mark>highlighted</mark>, and ",
  "<font color=\"red\">red text</font>."
)
  
sample2 <- paste0(
  "This is a plain text sample. This is a complicated overlapping text sample containing ",
  "<b>all bold, ",
  "<i>partially italic, ",
  "<u>one underlined (and italic) phrase</u></i>, ",
  "<mark>one highlighted phrase</mark>, and ",
  "<span style='color: #FF0000;'>one red colored phrase</span></b>."
)
  
sample3 <- paste0(
  "This is a plain text sample. This is a formatted text sample that is ",
  "<strong><em><u><mark><font color = 'blue'>bold, italic, ",
  "underlined, highlighted, and blue all at once.</font></mark></u></em></strong>"
)
  
sample4 <- paste0(
  "This is a plain text sample. This is a complicated overlapping text sample containing ",
  "<b>all bold, ",
  "<i>partially italic, ",
  "<u>one underlined (and italic) phrase</u></i>, ",
  "<mark>one yellow highlighted phrase</mark>, and ",
  "<span style='color: #FF0000; background-color: lightgreen;'>one red phrase highlighted in light green</span></b>."
)
  
# Define default format for sample input text
format_default <- fp_text(
  color = "black", 
  bold = FALSE,
  italic = FALSE, 
  underlined = FALSE,
  font.size = 11, 
  font.family = "Arial"
)

format_label <- update(format_default, bold = TRUE)
  
doc <- read_docx() %>%
  # Sample 1
  body_add_fpar(fpar(ftext("Sample 1 Input:", prop = format_label))) %>%
    body_add_fpar(fpar(ftext(as.character(sample1), prop = format_default))) %>%
    body_add_fpar(fpar(ftext("", prop = format_default))) %>%
    body_add_fpar(fpar(ftext("Sample 1 Output:", prop = format_label))) %>%
    body_add_fpar(html_parse(sample1)) %>% # Example usage
    body_add_fpar(fpar(ftext("", prop = format_default))) %>%
    # Sample 2
    body_add_fpar(fpar(ftext("Sample 2 Input:", prop = format_label))) %>%
    body_add_fpar(fpar(ftext(as.character(sample2), prop = format_default))) %>%
    body_add_fpar(fpar(ftext("", prop = format_default))) %>%
    body_add_fpar(fpar(ftext("Sample 2 Output:", prop = format_label))) %>%
    body_add_fpar(html_parse(sample2)) %>% # Example usage
    body_add_fpar(fpar(ftext("", prop = format_default))) %>%
    # Sample 3
    body_add_fpar(fpar(ftext("Sample 3 Input:", prop = format_label))) %>%
    body_add_fpar(fpar(ftext(as.character(sample3), prop = format_default))) %>%
    body_add_fpar(fpar(ftext("", prop = format_default))) %>%
    body_add_fpar(fpar(ftext("Sample 3 Output:", prop = format_label))) %>%
    body_add_fpar(html_parse(sample3)) %>% # Example usage
    body_add_fpar(fpar(ftext("", prop = format_default))) %>%
    # Sample 4
    body_add_fpar(fpar(ftext("Sample 4 Input:", prop = format_label))) %>%
    body_add_fpar(fpar(ftext(as.character(sample4), prop = format_default))) %>%
    body_add_fpar(fpar(ftext("", prop = format_default))) %>%
    body_add_fpar(fpar(ftext("Sample 4 Output:", prop = format_label))) %>%
    body_add_fpar(html_parse(sample4)) # Example usage
  

doc_path <- "HTML Parsing Demo.docx"
print(doc, target = doc_path) # Print word doc

# Optionally convert to PDF
# May need to launch Powershell as admin and run 'Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned'
convert_to_pdf <- FALSE
if (convert_to_pdf) {
  if (!requireNamespace("doconv", quietly = TRUE)) {
    stop("The 'doconv' package is required to convert to PDF. Please install it first.")
  }
  doconv::to_pdf(input = doc_path, output = "HTML Parsing Demo.pdf")
}