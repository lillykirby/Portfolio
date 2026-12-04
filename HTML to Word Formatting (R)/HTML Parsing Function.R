html_parse <- function(string,
                       color_default = "black", 
                       bold_default = FALSE, 
                       italic_default = FALSE, 
                       underlined_default = FALSE,
                       highlight_preferred = "yellow",
                       highlight_default = "transparent", 
                       txt_size_default = 11,
                       font_default = "Arial"
) {
  # Require officer and tidyverse for Word formatting
  pkgs <- c("officer", "tidyverse")
  missing <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]

  if (length(missing) > 0) {
    stop(
      "Missing required package(s): ", paste(missing, collapse = ", "),
      ". Install with install.packages(c(",
      paste0("'", missing, "'", collapse = ", "),
      ")).",
      call. = FALSE
    )
  }

  invisible(lapply(pkgs, library, character.only = TRUE))

  # ----- Define chunks for the formatting below -----
  # Split before '<' and after '>'; Clean split into vector
  split_text <- str_split(string, "(?=<)|(?<=>(?!$))")[[1]]
  split_text <- split_text[split_text != ""] #Remove empty strings
  
  # Convert to data frame
  chunks <- data.frame(
    text = split_text,
    stringsAsFactors = FALSE
  ) %>%
    mutate(
      #Check if string starts with '<' and ends with '>'
      is_html = grepl("^<.*>$", text),
      
      is_color = ifelse(is_html, grepl("(?<!background-)color", tolower(text), perl = TRUE), FALSE),
      color_tag = ifelse(is_color, sub("^<([[:alnum:]]+).*", "\\1", text), NA),
      
      is_bg_color = ifelse(is_html, grepl("background-color", tolower(text)), FALSE),
      bg_color_tag = ifelse(is_bg_color, sub("^<([[:alnum:]]+).*", "\\1", text), NA),
      
      is_txt_size = ifelse(is_html, grepl("font-size", tolower(text)), FALSE),
      txt_size_tag = ifelse(is_txt_size, sub("^<([[:alnum:]]+).*", "\\1", text), NA)
    ) %>%
    fill(color_tag, bg_color_tag, txt_size_tag, .direction = "down") %>%
    mutate(
      color_end = paste0("</", color_tag, ">"),
      bg_color_end = paste0("</", bg_color_tag, ">"),
      txt_size_tag = paste0("</", txt_size_tag, ">"),
      
      # Mark TRUE on open, FALSE on close, NA elsewhere
      color = case_when(
        is_color ~ trimws(sub(".*?(?<![\\w-])color\\s*[:=]\\s*[\"']?([^\"';>\\s.]+).*", "\\1", text, perl = TRUE)),
        text == color_end ~ color_default,
        TRUE ~ NA
      ),
      highlight = case_when(
        text == "<mark>" | is_bg_color ~ ifelse(is_bg_color, 
                                                trimws(sub(".*background-color\\s*[:=]\\s*[\"']?([^\"';>\\s.]+).*", "\\1", text)),
                                                highlight_preferred),
        text %in% c("</mark>", bg_color_end) ~ "transparent",
        TRUE ~ NA_character_
      ),
      bold = case_when(
        text %in% c("<b>", "<strong>") ~ TRUE,
        text %in% c("</b>", "</strong>") ~ FALSE,
        TRUE ~ NA
      ),
      italic = case_when(
        text %in% c("<i>", "<em>") ~ TRUE,
        text %in% c("</i>", "</em>") ~ FALSE,
        TRUE ~ NA
      ),
      underlined = case_when(
        text == "<u>" ~ TRUE,
        text == "</u>" ~ FALSE,
        TRUE ~ NA
      ),
      # Extract font size & convert px to pt directly into a single numeric column
      txt_size = case_when(
        is_txt_size ~ {
          raw_val <- trimws(sub(".*font-size\\s*[:=]\\s*[\"']?([^\"';>\\s.]+).*", "\\1", text))
          num_val <- ifelse(is_txt_size, parse_number(raw_val), NA_real_)
          ifelse(grepl("px", raw_val, ignore.case = TRUE), num_val * 0.75, num_val)
        },
        text == txt_size_tag ~ as.numeric(txt_size_default),
        TRUE ~ NA_real_
      ),
      font = font_default
    ) %>%
    fill(bold, italic, underlined, highlight, color, txt_size, .direction = "down") %>%
    mutate(
      bold       = coalesce(bold, bold_default),
      italic     = coalesce(italic, italic_default),
      underlined = coalesce(underlined, underlined_default),
      highlight  = coalesce(highlight, highlight_default),
      color = coalesce(color, color_default),
      txt_size = coalesce(txt_size, parse_number(as.character(txt_size_default)))
    ) %>%
    dplyr::filter(!is_html)
  
  for (n in 1:nrow(chunks)) {
    # ----- Apply formatting -----
    format <- fp_text(
      color = chunks$color[n], 
      bold = chunks$bold[n],
      italic = chunks$italic[n], 
      underlined = chunks$underlined[n],
      shading.color = chunks$highlight[n],
      font.size = chunks$txt_size[n], 
      font.family = chunks$font[n]
    )
    
    # Initialize list to store formatted chunks if needed
    if (n == 1){
      formatted_par <- list()
    }
    formatted_par[[n]] <- ftext(chunks$text[n], prop = format)
  }

  # Return formatted paragraph
  fpar(values = formatted_par)
}