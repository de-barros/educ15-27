# The shared look of the lecture decks: colors, handwriting and recurring figures.
# Every deck sources this through R/slide-things.R. The colors come from the 2024
# decks, darkened where they carry text or an outline, so they pass WCAG 2.1 AA.
#
# Each color has one job:
#   blue   bars and dots of data
#   red    a model: the outline of a theoretical curve, with a salmon fill and red
#          tails, and the regression line
#   gold   what the regression line misses
#   blue, gold, green   groups 1, 2 and 3, always with a direct label as well
#   pink   handwritten notes
# The *_fill colors are too pale to stand alone. Give each one its darker outline.

clr_blue <- "#0078c8"
clr_blue_fill <- "#9bd7f7"
clr_gold <- "#8f5f00"
clr_gold_fill <- "#ffd052"
clr_green <- "#1d7a37"
clr_green_fill <- "#97dfa2"
clr_red <- "#d02424"
clr_red_fill <- "#fcc4b5"
clr_purple <- "#7b2cbf"
clr_purple_fill <- "#dcc3f2"
clr_navy <- "#1f4470"
clr_ink <- "#1f2933"
clr_note <- "#c2247a"

# The names the decks use
clr_bar <- clr_blue
clr_soft <- clr_blue_fill
clr_curve <- clr_red
clr_curve_fill <- clr_red_fill
clr_mean <- "#c8102e"
clr_median <- clr_navy
clr_mode <- clr_purple

theme_slides <- function(base_size = 20) {
  ggplot2::theme_minimal(base_size = base_size, base_family = "Fira Sans Condensed") +
    ggplot2::theme(panel.grid.minor = ggplot2::element_blank(),
                   panel.grid.major.x = ggplot2::element_blank(),
                   axis.title = ggplot2::element_text(face = "bold"),
                   strip.text = ggplot2::element_text(face = "bold", size = ggplot2::rel(1)))
}

# A handwritten note on a plot, in pink, and an arrow to go with it ----
hand_note <- function(x, y, label, size = 9, angle = 3, hjust = 0.5, vjust = 0.5, color = clr_note) {
  ggplot2::annotate("text", x = x, y = y, label = label, size = size, angle = angle, hjust = hjust,
                    vjust = vjust, color = color, family = "Caveat", fontface = "bold", lineheight = 0.82)
}

hand_arrow <- function(x, y, xend, yend, curvature = 0.2, color = clr_note, linewidth = 0.9) {
  ggplot2::annotate("curve", x = x, y = y, xend = xend, yend = yend, curvature = curvature, color = color,
                    linewidth = linewidth, arrow = grid::arrow(length = grid::unit(0.13, "inches"), type = "closed"))
}

# The cycle from the population to a sample and back, after the book's figure ----
# `steps` are the handwritten notes for its four stops, clockwise from the top. An
# NA leaves a note out.
cycle_plot <- function(steps = rep(NA_character_, 4), size = 6.2, note_size = 8.8) {
  stops <- data.frame(
    x = c(0, 1.5, 0, -1.5), y = c(1, 0, -1, 0),
    label = c("THE POPULATION\nAll the people we care about", "We select\na sample",
              "THE SAMPLE\nThe people in our study", "We generalize\nthe results")
  )
  arrows <- data.frame(x = c(1.16, 1.5, -1.12, -1.5), y = c(0.78, -0.26, -0.82, 0.26),
                       xend = c(1.5, 1.12, -1.5, -1.16), yend = c(0.26, -0.82, -0.26, 0.78))
  notes <- data.frame(x = c(1.62, 2.24, 1.62, -2.3), y = c(0.98, -0.02, -0.98, 0),
                      hjust = c(0, 0, 0, 1), label = steps)
  pointers <- data.frame(x = c(1.56, 2.2, 1.56, -2.26), y = c(1.04, 0, -1.04, 0),
                         xend = c(0.98, 1.96, 0.9, -2.03), yend = c(1.04, 0, -1.04, 0))
  keep <- !is.na(steps)

  p <- ggplot2::ggplot() +
    ggplot2::geom_curve(data = arrows, ggplot2::aes(x = x, y = y, xend = xend, yend = yend),
                        curvature = -0.22, linewidth = 2.6, color = "#2b9be0",
                        arrow = grid::arrow(length = grid::unit(0.24, "inches"), type = "closed")) +
    ggplot2::geom_text(data = stops, ggplot2::aes(x = x, y = y, label = label), size = size,
                       lineheight = 0.95, fontface = "bold", color = clr_ink, family = "Fira Sans Condensed")
  if (any(keep)) {
    p <- p +
      ggplot2::geom_text(data = notes[keep, ], ggplot2::aes(x = x, y = y, label = label, hjust = hjust), angle = 2,
                         size = note_size, lineheight = 0.8, fontface = "bold", color = clr_note, family = "Caveat") +
      ggplot2::geom_segment(data = pointers[keep, ], ggplot2::aes(x = x, y = y, xend = xend, yend = yend),
                            color = clr_note, linewidth = 0.8,
                            arrow = grid::arrow(length = grid::unit(0.12, "inches"), type = "closed"))
  }
  wide <- if (any(keep)) c(-3.9, 4.25) else c(-2.1, 2.1)
  p +
    ggplot2::coord_cartesian(xlim = wide, ylim = c(-1.3, 1.3), expand = FALSE) +
    ggplot2::theme_void()
}

# Two circles that overlap by r2, the share of the variance they have in common ----
shared_variance <- function(r2, x_label = "X", y_label = "Y", share_label = NULL, size = 7) {
  lens <- function(d) 2 * acos(d / 2) - (d / 2) * sqrt(4 - d^2)
  gap <- if (r2 <= 0) 2.15 else if (r2 >= 1) 0 else uniroot(function(d) lens(d) - r2 * pi, c(0, 2))$root
  a <- seq(0, 2 * pi, length.out = 300)
  half <- acos(min(gap / 2, 1))
  right <- seq(-half, half, length.out = 100)
  left <- seq(pi - half, pi + half, length.out = 100)
  p <- ggplot2::ggplot() +
    ggplot2::annotate("polygon", x = cos(a) - gap / 2, y = sin(a), fill = clr_blue_fill) +
    ggplot2::annotate("polygon", x = cos(a) + gap / 2, y = sin(a), fill = clr_gold_fill)
  if (r2 > 0) {
    p <- p + ggplot2::annotate("polygon", x = c(cos(right) - gap / 2, cos(left) + gap / 2),
                               y = c(sin(right), sin(left)), fill = clr_green)
  }
  p <- p +
    ggplot2::annotate("path", x = cos(a) - gap / 2, y = sin(a), color = clr_blue, linewidth = 1.4) +
    ggplot2::annotate("path", x = cos(a) + gap / 2, y = sin(a), color = clr_gold, linewidth = 1.4) +
    ggplot2::annotate("text", x = c(-1, 1) * (gap / 2 + 0.55), y = 1.13, label = c(x_label, y_label), size = size,
                      color = c(clr_blue, clr_gold), fontface = "bold", family = "Fira Sans Condensed")
  if (!is.null(share_label)) {
    p <- p + ggplot2::annotate("text", x = 0, y = 0, label = share_label, size = size, color = "white",
                               fontface = "bold", family = "Fira Sans Condensed")
  }
  p + ggplot2::coord_equal(xlim = c(-2.15, 2.15), ylim = c(-1.05, 1.28)) + ggplot2::theme_void()
}

# A total that splits into two parts, as boxes with arrows ----
# Each box is c(heading, text). `notes` are handwritten, under the two parts.
split_plot <- function(total, left, right, notes = c(NA, NA), size = 6.6) {
  boxes <- data.frame(x = c(0, -1, 1), y = c(1, 0, 0), wide = c(0.78, 0.86, 0.86),
                      head = c(total[1], left[1], right[1]), text = c(total[2], left[2], right[2]),
                      line = c(clr_navy, clr_blue, clr_gold), fill = c("#dbe6f3", clr_blue_fill, clr_gold_fill))
  p <- ggplot2::ggplot(boxes) +
    ggplot2::annotate("segment", x = c(-0.3, 0.3), xend = c(-0.8, 0.8), y = 0.68, yend = 0.36, color = clr_navy,
                      linewidth = 1.5, arrow = grid::arrow(length = grid::unit(0.2, "inches"), type = "closed")) +
    ggplot2::geom_rect(ggplot2::aes(xmin = x - wide, xmax = x + wide, ymin = y - 0.31, ymax = y + 0.31,
                                    fill = I(fill), color = I(line)), linewidth = 1.3) +
    ggplot2::geom_text(ggplot2::aes(x = x, y = y + 0.13, label = head), size = size + 0.8, fontface = "bold",
                       color = clr_ink, family = "Fira Sans Condensed") +
    ggplot2::geom_text(ggplot2::aes(x = x, y = y - 0.12, label = text), size = size - 0.4, color = clr_ink,
                       lineheight = 0.9, family = "Fira Sans Condensed")
  for (i in 1:2) if (!is.na(notes[i])) p <- p + hand_note(c(-1, 1)[i], -0.5, notes[i], angle = c(2, -2)[i])
  low <- if (all(is.na(notes))) -0.36 else -0.72
  p + ggplot2::coord_cartesian(xlim = c(-1.95, 1.95), ylim = c(low, 1.36), expand = FALSE) + ggplot2::theme_void()
}

# The real poll behind the margin of error in Decks 6 and 8 ----
# Harvard Youth Poll, 53rd edition, September 30 to October 7, 2026, question 57:
# "How serious a threat, if at all, do you think each of the following is to your
# long-term financial security? Artificial intelligence (AI) replacing jobs." The
# other 6% gave no answer. The margin is the one Harvard reports for the full sample.
youth_poll <- list(n = 2024, margin = 2.61, serious = 64, not_serious = 20, not_sure = 10)

poll_plot <- function(note, poll = youth_poll) {
  answers <- data.frame(answer = factor(c("Serious", "Not serious", "Not sure"),
                                        levels = c("Serious", "Not serious", "Not sure")),
                        pct = c(poll$serious, poll$not_serious, poll$not_sure))
  ggplot2::ggplot(answers, ggplot2::aes(x = answer, y = pct)) +
    ggplot2::geom_col(width = 0.62, fill = clr_blue) +
    ggplot2::geom_errorbar(ggplot2::aes(ymin = pct - poll$margin, ymax = pct + poll$margin),
                           width = 0.24, linewidth = 1.1, color = "black") +
    ggplot2::geom_text(ggplot2::aes(y = pct + poll$margin, label = paste0(pct, "%")), vjust = -0.5,
                       size = 8, fontface = "bold", family = "Fira Sans Condensed", color = clr_ink) +
    hand_note(2.55, 56, note, size = 10) +
    hand_arrow(1.92, 58, 1.2, 65.6, curvature = 0.15) +
    ggplot2::scale_y_continuous(limits = c(0, 76), expand = c(0, 0)) +
    ggplot2::labs(x = NULL, y = NULL,
                  title = "How serious a threat is AI replacing jobs\nto your long-term financial security?") +
    theme_slides(base_size = 21) +
    ggplot2::theme(axis.text.y = ggplot2::element_blank(), panel.grid.major.y = ggplot2::element_blank(),
                   axis.text.x = ggplot2::element_text(color = clr_ink),
                   plot.title = ggplot2::element_text(face = "bold", size = 20, hjust = 0.5, lineheight = 1.05))
}

# The people picture from the 2024 decks, with its labels as real text ----
# Use it in a chunk with results="asis".
people_figure <- function(population = "Population", sampling = "Sampling", assign = "Random assignment",
                          control = "Control<br>(gets the program later)", treatment = "Treatment", class = "") {
  cat(glue::glue(
    '<div class="people {class}">\n',
    '<img src="img/people.png" alt="A large circle filled with many people in five colors. Two arrows lead to two smaller circles, each with a mix of the same colors. A laptop sits next to the lower one.">\n',
    '<span style="left: 143px; top: 366px;">{population}</span>\n',
    '<span style="left: 440px; top: 180px;">{sampling}</span>\n',
    '<span style="left: 612px; top: 166px;">{assign}</span>\n',
    '<span class="side" style="left: 705px; top: 68px;">{control}</span>\n',
    '<span class="side" style="left: 705px; top: 250px;">{treatment}</span>\n',
    '</div>\n'
  ))
}

# Four steps as cards, with arrows between them ----
# Each step is c(heading, text) or c(heading, text, value). HTML and \( \) math both
# work. Use it in a chunk with results="asis".
step_cards <- function(..., colors = c("blue", "gold", "green", "purple")) {
  steps <- list(...)
  cards <- vapply(seq_along(steps), function(i) {
    s <- steps[[i]]
    value <- if (length(s) > 2) paste0('<span class="value">', s[3], '</span>') else ""
    paste0('<div class="card ', colors[i], '"><strong>', s[1], '</strong>', s[2], value, '</div>')
  }, character(1))
  cat('<div class="cards">\n', paste(cards, collapse = "\n"), '\n</div>\n', sep = "")
}
