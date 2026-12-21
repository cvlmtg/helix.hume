;;; Stand-ins for the other plugins' commands the plugin binds keys for: each
;;; pastes its own name, so a check sees which command a key ran.
(load-plugin! "core:stdlib")
(for-each
  (lambda (name)
    (define-command! name "stand-in" (lambda (pane) (paste-text! pane name))))
  '("pickers/files" "pickers/buffers" "pickers/git-modified"
    "lsp/hover" "lsp/document-symbols" "lsp/workspace-symbols" "lsp/rename"
    "lsp/code-actions" "lsp/references" "lsp/format-source"
    "lsp/goto-next-diagnostic" "lsp/goto-prev-diagnostic"
    "grep/picker"))
;; A script function taking what core:lsp's takes: the buffer, then `done`,
;; then optional ranges. The plugin calls it with a command's pane.
(define-function! "lsp/format-document" "stand-in"
  (lambda (pane done . ranges) (paste-text! pane "lsp/format-document")))
(load-plugin! "@PLUGIN@")
