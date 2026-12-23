# <b> is bold, and other HTML is removed with a warning

    Code
      lines <- label_lines("Excluded<sup>a</sup> <i>(n = 3)</i>")
    Condition
      Warning:
      HTML tags in box labels are no longer rendered, apart from <br> and <b>.
      i The other tags were removed. Labels support line breaks, bullets, indentation, and `**bold**`.
      This warning is displayed once every 8 hours.

