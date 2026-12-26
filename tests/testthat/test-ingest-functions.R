test_that("get_raw_methods() traverses top-level and nested resources", {
  ingest_path <- system.file(
    "discovery-doc-ingest",
    "ingest-functions.R",
    package = "gargle"
  )
  env <- new.env(parent = globalenv())
  exprs <- parse(ingest_path)
  for (expr in exprs) {
    if (!is.call(expr) || !identical(expr[[1]], as.name("library"))) {
      eval(expr, envir = env)
    }
  }

  dd <- list(
    methods = list(
      ping = list(id = "api.ping", path = "ping")
    ),
    resources = list(
      projects = list(
        resources = list(
          locations = list(
            methods = list(
              get = list(id = "api.projects.locations.get", path = "v1/{+name}")
            ),
            resources = list(
              secrets = list(
                methods = list(
                  list = list(
                    id = "api.projects.locations.secrets.list",
                    path = "v1/{+parent}/secrets"
                  )
                )
              )
            )
          ),
          secrets = list(
            methods = list(
              get = list(id = "api.projects.secrets.get", path = "v1/{+name}")
            )
          )
        )
      )
    )
  )

  methods <- env$get_raw_methods(dd)
  expect_equal(
    names(methods),
    c(
      "api.ping",
      "api.projects.locations.get",
      "api.projects.locations.secrets.list",
      "api.projects.secrets.get"
    )
  )
  expect_equal(
    methods[["api.projects.locations.secrets.list"]]$path,
    "v1/{+parent}/secrets"
  )
  expect_equal(
    env$get_raw_methods(list()),
    stats::setNames(list(), character())
  )
})
