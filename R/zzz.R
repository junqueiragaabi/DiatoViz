# nocov start
.onLoad <- function(libname, pkgname) {
  # register the S7 method for element_grob() of element_diatom_code
  S7::methods_register()
}
# nocov end
