// this code was generated using the rkwarddev package.
// perhaps don't make changes here, but in the rkwarddev script instead!

function preview(){
	
    function getCols(id) {
        var raw = getValue(id);
        if (!raw) return [];
        return raw.split("\n").filter(function(n){ return n != ""; }).map(function(item) {
            if (item.indexOf("[[") > -1) {
                var m = item.match(/\[\[\"(.*?)\"\]\]/);
                return m ? m[1] : item;
            } else if (item.indexOf("$") > -1) {
                return item.substring(item.lastIndexOf("$") + 1);
            }
            return item;
        });
    }

    function escR(str) {
        return String(str).replace(/"/g, "\\\"");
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

        var cols_r = "c(" + cols.map(function(c) { return "\"" + escR(c) + "\""; }).join(", ") + ")";

        echo("target_cols <- " + cols_r + "\n");
        if (isPreview) {
            echo(targetObj + " <- head(" + df + "[, target_cols, drop = FALSE], 50)\n");
        } else {
            echo(targetObj + " <- " + df + "\n");
        }

        echo("for (col in target_cols) {\n");
        if (use_na_pattern) {
            echo("  res <- as.character(" + targetObj + "[[col]])\n");
            var rep_val = use_na_rep ? "NA_character_" : "\"" + replacement + "\"";
            echo("  res[is.na(res)] <- " + rep_val + "\n");
        } else {
            var rOptions = [];
            rOptions.push("pattern = \"" + pattern + "\"");
            rOptions.push(use_na_rep ? "replacement = NA_character_" : "replacement = \"" + replacement + "\"");
            rOptions.push("x = as.character(" + targetObj + "[[col]])");
            if (ignore_case) { rOptions.push("ignore.case = TRUE"); }
            if (use_perl)    { rOptions.push("perl = TRUE"); }
            if (is_fixed)    { rOptions.push("fixed = TRUE"); }
            if (use_bytes)   { rOptions.push("useBytes = TRUE"); }
            echo("  res <- " + func + "(" + rOptions.join(", ") + ")\n");
        }

        if (as_factor) {
            echo("  res <- as.factor(res)\n");
        }
        echo("  " + targetObj + "[[paste0(col, \"" + suffix + "\")]] <- res\n");
        echo("}\n");
    }
  
    buildBatchCode("preview_data", true);
  
}

function preprocess(is_preview){
	// add requirements etc. here

}

function calculate(is_preview){
	// read in variables from dialog


	// the R code to be evaluated

    function getCols(id) {
        var raw = getValue(id);
        if (!raw) return [];
        return raw.split("\n").filter(function(n){ return n != ""; }).map(function(item) {
            if (item.indexOf("[[") > -1) {
                var m = item.match(/\[\[\"(.*?)\"\]\]/);
                return m ? m[1] : item;
            } else if (item.indexOf("$") > -1) {
                return item.substring(item.lastIndexOf("$") + 1);
            }
            return item;
        });
    }

    function escR(str) {
        return String(str).replace(/"/g, "\\\"");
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

        var cols_r = "c(" + cols.map(function(c) { return "\"" + escR(c) + "\""; }).join(", ") + ")";

        echo("target_cols <- " + cols_r + "\n");
        if (isPreview) {
            echo(targetObj + " <- head(" + df + "[, target_cols, drop = FALSE], 50)\n");
        } else {
            echo(targetObj + " <- " + df + "\n");
        }

        echo("for (col in target_cols) {\n");
        if (use_na_pattern) {
            echo("  res <- as.character(" + targetObj + "[[col]])\n");
            var rep_val = use_na_rep ? "NA_character_" : "\"" + replacement + "\"";
            echo("  res[is.na(res)] <- " + rep_val + "\n");
        } else {
            var rOptions = [];
            rOptions.push("pattern = \"" + pattern + "\"");
            rOptions.push(use_na_rep ? "replacement = NA_character_" : "replacement = \"" + replacement + "\"");
            rOptions.push("x = as.character(" + targetObj + "[[col]])");
            if (ignore_case) { rOptions.push("ignore.case = TRUE"); }
            if (use_perl)    { rOptions.push("perl = TRUE"); }
            if (is_fixed)    { rOptions.push("fixed = TRUE"); }
            if (use_bytes)   { rOptions.push("useBytes = TRUE"); }
            echo("  res <- " + func + "(" + rOptions.join(", ") + ")\n");
        }

        if (as_factor) {
            echo("  res <- as.factor(res)\n");
        }
        echo("  " + targetObj + "[[paste0(col, \"" + suffix + "\")]] <- res\n");
        echo("}\n");
    }
  
    buildBatchCode("replaced.df", false);
  
}

function printout(is_preview){
	// read in variables from dialog


	// printout the results
	if(!is_preview) {
		new Header(i18n("Pattern Replacement (sub/gsub) results")).print();	
	}
    echo("rk.header(\"Pattern replacement results saved to: " + getValue("save_obj.objectname") + "\", level=3);\n");
  
	if(!is_preview) {
		//// save result object
		// read in saveobject variables
		var saveObj = getValue("save_obj");
		var saveObjActive = getValue("save_obj.active");
		var saveObjParent = getValue("save_obj.parent");
		// assign object to chosen environment
		if(saveObjActive) {
			echo(".GlobalEnv$" + saveObj + " <- replaced.df\n");
		}	
	}

}

