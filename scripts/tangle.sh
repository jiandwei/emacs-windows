#!/usr/bin/env bash
# Generate Emacs startup files without loading third-party packages.
set -euo pipefail
root="$(cd -- "$(dirname -- "$0")/.." && pwd)"
emacs_bin="${EMACS:-emacs}"
if ! command -v "$emacs_bin" >/dev/null 2>&1; then
    printf '%s\n' 'Emacs 30+ is required; install Emacs first.' >&2
    exit 1
fi
case "${1:-}" in
    --check)
        tmp="$(mktemp -d)"
        trap 'rm -rf -- "$tmp"' EXIT
        cp -- "$root/init.org" "$tmp/init.org"
        cd -- "$tmp"
        ;;
    ""|--tangle)
        cd -- "$root"
        ;;
    *)
        printf 'Usage: %s [--check|--tangle]\n' "$0" >&2
        exit 2
        ;;
esac
"$emacs_bin" -Q --batch --eval \
  '(progn
     (unless (>= emacs-major-version 30)
       (error "Emacs 30 or later is required"))
     (require (quote org))
     (require (quote ob-tangle))
     (let ((enable-local-variables nil)
           (enable-local-eval nil))
       (org-babel-tangle-file "init.org"))
     (dolist (file (quote ("early-init.el" "init.el")))
       (unless (file-readable-p file)
         (error "Missing tangled file: %s" file))
       (with-temp-buffer
         (insert-file-contents file)
         (emacs-lisp-mode)
         (check-parens)
         (goto-char (point-min))
         (forward-comment (point-max))
         (while (not (eobp))
           (read (current-buffer))
           (forward-comment (point-max))))
       (message "Syntax OK: %s" file)))'
