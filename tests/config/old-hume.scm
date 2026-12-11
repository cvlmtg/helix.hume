;;; An editor older than the supported version: the plugin must refuse to
;;; load, naming itself and the version it needs. Each plugin runs in its own
;;; environment, so the plugin's forms are included here, where the stand-in
;;; version check is defined.
(load-plugin! "core:stdlib")
(define (hume-version>=? major minor patch) #f)
(include "@PLUGIN_DIR@/plugin.scm")
