local({
  # Golden Rule 1: Single script wrapped in local()
  require(rkwarddev)
  rkwarddev.required("0.08-1")

  # Define plugin metadata
  about.info <- rk.XML.about(
    name = "rk.gsub.sub",
    author = person(
      given = "Alfonso",
      family = "Cano Robles",
      email = "alfonso.cano@correo.buap.mx",
      role = c("aut", "cre")
    ),
    about = list(
      desc = "RKWard GUI for batch sub() and gsub() pattern replacement across multiple data frame variables.",
      version = "0.1.0",
      date = format(Sys.Date(), "%Y-%m-%d"),
      url = "https://github.com/AlfCano/rk.gsub.sub",
      license = "GPL (>= 3)"
    )
  )

  # Golden Rule 2: Help file
  plugin_help_list <- list(
    title = "Pattern Replacement (sub/gsub)",
    summary = "This plugin provides a graphical interface for batch pattern replacement using base R sub() and gsub() across one or more columns of a data frame.",
    usage = "Select a data frame (the variable selector auto-focuses on its columns), choose one or more character/factor variables, specify the pattern and replacement, configure options, and save or preview the resulting data frame.",
    sections = list(
      "Data & Variables" = "Select a data.frame first to auto-focus the variable selector, then pick one or more target columns.",
      "Function" = "Choose between 'gsub' (replaces all occurrences) and 'sub' (replaces only the first occurrence per string).",
      "Pattern & Replacement" = "Enter a regular expression or fixed string, or check 'Use NA' to match or insert missing values.",
      "Options & Output" = "Control matching behavior (ignore.case, perl, fixed, useBytes), set a suffix for new columns (leave empty to overwrite inside the saved data frame), and optionally convert results to factor."
    )
  )
  help_doc <- rk.rkh.doc(
    title = rk.rkh.title(text = plugin_help_list$title),
    summary = rk.rkh.summary(plugin_help_list$summary),
    usage = rk.rkh.usage(plugin_help_list$usage),
    sections = lapply(names(plugin_help_list$sections), function(title) {
      rk.rkh.section(title, plugin_help_list$sections[[title]])
    })
  )

  ## UI components
  var_selector <- rk.XML.varselector(id.name = "main_var_selector")
  df_varslot <- rk.XML.varslot(
    label = "Data frame",
    source = "main_var_selector",
    classes = "data.frame",
    required = TRUE,
    id.name = "df_varslot"
  )
  x_varslot <- rk.XML.varslot(
    label = "Variables to process (x)",
    source = "main_var_selector",
    classes = c("character", "factor"),
    multi = TRUE,
    required = TRUE,
    id.name = "x_varslot"
  )

  # Auto-Focus logic (Golden Rule 11)
  logic_main <- rk.XML.logic(
    rk.XML.connect(governor = df_varslot, get = "available", client = var_selector, set = "root")
  )

  func_dropdown <- rk.XML.dropdown(
    label = "Function to use",
    options = list(
      "Global replacement (gsub)" = list(val = "gsub", chk = TRUE),
      "First replacement (sub)" = list(val = "sub")
    ),
    id.name = "func_dropdown"
  )

  na_pattern_cbox <- rk.XML.cbox(label = "Use NA as pattern", value = "1", id.name = "na_pattern_cbox")
  pattern_input <- rk.XML.input(label = "Pattern", id.name = "pattern_input")
  pattern_frame <- rk.XML.frame(na_pattern_cbox, pattern_input, label = "Pattern")

  na_cbox <- rk.XML.cbox(label = "Use NA as replacement", value = "1", id.name = "na_cbox")
  replacement_input <- rk.XML.input(label = "Replacement", id.name = "replacement_input")
  replacement_frame <- rk.XML.frame(na_cbox, replacement_input, label = "Replacement")

  ignorecase_cbox <- rk.XML.cbox(label = "ignore.case", value = "1", id.name = "ignorecase_cbox")
  perl_cbox <- rk.XML.cbox(label = "perl", value = "1", id.name = "perl_cbox")
  fixed_cbox <- rk.XML.cbox(label = "fixed", chk = TRUE, value = "1", id.name = "fixed_cbox")
  usebytes_cbox <- rk.XML.cbox(label = "useBytes", value = "1", id.name = "usebytes_cbox")
  options_frame <- rk.XML.frame(
    ignorecase_cbox, perl_cbox, fixed_cbox, usebytes_cbox, label = "Matching Options"
  )

  suffix_input <- rk.XML.input(
    label = "New column suffix (empty = overwrite)",
    initial = "_rep",
    id.name = "suffix_input"
  )
  as_factor_cbox <- rk.XML.cbox(label = "Convert results to factor", value = "1", id.name = "as_factor_cbox")
  save_obj <- rk.XML.saveobj(
    label = "Save result data frame to", initial = "replaced.df", chk = TRUE, id.name = "save_obj"
  )
  preview_button <- rk.XML.preview(mode = "data")

  # Compact Tabbed Dialog
  dialog_content <- rk.XML.dialog(
    label = "Pattern Replacement (sub/gsub)",
    child = rk.XML.row(
      var_selector,
      rk.XML.col(
        rk.XML.tabbook(tabs = list(
          "Data & Pattern" = rk.XML.col(
            df_varslot,
            x_varslot,
            func_dropdown,
            pattern_frame,
            replacement_frame,
            rk.XML.stretch()
          ),
          "Options & Output" = rk.XML.col(
            options_frame,
            suffix_input,
            as_factor_cbox,
            rk.XML.stretch(),
            preview_button,
            save_obj
          )
        ))
      )
    )
  )

  ## JavaScript Helpers & Generator
  js_helpers <- '
    function getCols(id) {
        var raw = getValue(id);
        if (!raw) return [];
        return raw.split("\\n").filter(function(n){ return n != ""; }).map(function(item) {
            if (item.indexOf("[[") > -1) {
                var m = item.match(/\\[\\[\\"(.*?)\\"\\]\\]/);
                return m ? m[1] : item;
            } else if (item.indexOf("$") > -1) {
                return item.substring(item.lastIndexOf("$") + 1);
            }
            return item;
        });
    }

    function escR(str) {
        return String(str).replace(/"/g, "\\\\\\"");
    }

    function buildBatchCode(targetObj, isPreview) {
        var df = getValue("df_varslot");
        var cols = getCols("x_varslot");
        if (!df || cols.length === 0) return;

        var func = getValue("func_dropdown");
        var use_na_pattern = getValue("na_pattern_cbox") == "1";
        var pattern = escR(getValue("pattern_input"));
        var use_na_rep = getValue("na_cbox") == "1";
        var replacement = escR(getValue("replacement_input"));
        var ignore_case = getValue("ignorecase_cbox") == "1";
        var use_perl = getValue("perl_cbox") == "1";
        var is_fixed = getValue("fixed_cbox") == "1";
        var use_bytes = getValue("usebytes_cbox") == "1";
        var suffix = escR(getValue("suffix_input"));
        var as_factor = getValue("as_factor_cbox") == "1";

        var cols_r = "c(" + cols.map(function(c) { return "\\"" + escR(c) + "\\""; }).join(", ") + ")";

        echo("target_cols <- " + cols_r + "\\n");
        if (isPreview) {
            echo(targetObj + " <- head(" + df + "[, target_cols, drop = FALSE], 50)\\n");
        } else {
            echo(targetObj + " <- " + df + "\\n");
        }

        echo("for (col in target_cols) {\\n");
        if (use_na_pattern) {
            echo("  res <- as.character(" + targetObj + "[[col]])\\n");
            var rep_val = use_na_rep ? "NA_character_" : "\\"" + replacement + "\\"";
            echo("  res[is.na(res)] <- " + rep_val + "\\n");
        } else {
            var rOptions = [];
            rOptions.push("pattern = \\"" + pattern + "\\"");
            rOptions.push(use_na_rep ? "replacement = NA_character_" : "replacement = \\"" + replacement + "\\"");
            rOptions.push("x = as.character(" + targetObj + "[[col]])");
            if (ignore_case) { rOptions.push("ignore.case = TRUE"); }
            if (use_perl)    { rOptions.push("perl = TRUE"); }
            if (is_fixed)    { rOptions.push("fixed = TRUE"); }
            if (use_bytes)   { rOptions.push("useBytes = TRUE"); }
            echo("  res <- " + func + "(" + rOptions.join(", ") + ")\\n");
        }

        if (as_factor) {
            echo("  res <- as.factor(res)\\n");
        }
        echo("  " + targetObj + "[[paste0(col, \\"" + suffix + "\\")]] <- res\\n");
        echo("}\\n");
    }
  '

  js_calc <- paste0(js_helpers, '
    buildBatchCode("replaced.df", false);
  ')

  js_gsub_preview <- paste0(js_helpers, '
    buildBatchCode("preview_data", true);
  ')

  js_print <- '
    echo("rk.header(\\"Pattern replacement results saved to: " + getValue("save_obj.objectname") + "\\", level=3);\\n");
  '

  # Create the plugin skeleton
  rk.plugin.skeleton(
    about = about.info,
    path = ".",
    xml = list(dialog = dialog_content, logic = logic_main),
    js = list(
      calculate = js_calc,
      preview = js_gsub_preview,
      printout = js_print
    ),
    rkh = list(help = help_doc),
    pluginmap = list(
      name = "Pattern Replacement (sub/gsub)",
      hierarchy = list("data")
    ),
    create = c("pmap", "xml", "js", "desc", "rkh"),
    load = TRUE,
    overwrite = TRUE,
    show = FALSE
  )

  cat("\nPlugin 'rk.gsub.sub' (v0.1.0) generated.\n")
})
