;;; init.el --- generated from README.org  -*- lexical-binding: t; -*-
;; DO NOT EDIT: generated from README.org; edit that file and save it.
;;; Code:

(setq custom-file (locate-user-emacs-file "custom.el"))
(load custom-file 'noerror 'nomessage)

(use-package package
  :ensure nil
  :config
  (add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t))

(use-package use-package
  :ensure nil
  :custom
  (use-package-always-ensure t))

(use-package exec-path-from-shell
  :custom
  (exec-path-from-shell-warn-duration-millis 2000)
  :init
  (exec-path-from-shell-initialize))

(defun my-tangle-config ()
  "Tangle README.org after saving it."
  (when (equal buffer-file-name (expand-file-name "README.org" user-emacs-directory))
    (org-babel-tangle)))
(add-hook 'after-save-hook #'my-tangle-config)

(use-package emacs
  :ensure nil
  :custom
  (initial-scratch-message nil)
  (use-dialog-box nil)
  (use-short-answers t)
  (confirm-kill-processes nil)          ; quit even with running processes
  (enable-recursive-minibuffers t)      ; commands inside the minibuffer
  ;; M-x hides commands that do not apply to the current mode
  (read-extended-command-predicate #'command-completion-default-include-p)
  ;; cursor cannot enter the minibuffer prompt
  (minibuffer-prompt-properties
   '(read-only t cursor-intangible t face minibuffer-prompt))
  ;; no dictionary words as completions in text modes (since Emacs 30);
  ;; with corfu's auto popup they would appear on every word
  (text-mode-ispell-word-completion nil)
  (sentence-end-double-space nil)       ; one space ends a sentence
  (save-interprogram-paste-before-kill t) ; keep text copied in other apps
  (scroll-preserve-screen-position t)   ; point keeps its screen line
  (kill-do-not-save-duplicates t)
  (history-delete-duplicates t)
  (mouse-drag-copy-region nil)          ; trackpad selection doesn't copy
  (fill-column 80)
  ;; faster redisplay and scrolling in long files; no right-to-left text,
  ;; so skip the bidi scan
  (redisplay-skip-fontification-on-input t)
  (fast-but-imprecise-scrolling t)
  (bidi-paragraph-direction 'left-to-right)
  (bidi-inhibit-bpa t)
  :bind
  (("C-x k" . kill-current-buffer)
   ;; no accidental font resizing with the trackpad
   ("<pinch>" . ignore)
   ("<C-wheel-up>" . ignore)
   ("<C-wheel-down>" . ignore))
  :config
  (delete-selection-mode 1)             ; typing replaces the selection
  (global-visual-line-mode 1)           ; soft-wrap at word boundaries
  (column-number-mode 1)
  (winner-mode 1)                       ; C-c <left>/<right>: layout undo/redo
  (blink-cursor-mode -1))

(use-package ns-win
  :ensure nil
  :if (eq system-type 'darwin)
  :custom
  (mac-option-modifier 'meta)
  (mac-right-option-modifier 'meta)
  (mac-control-modifier 'control)
  :config
  (menu-bar-mode 1))

(defun my-focus-selected-frame ()
  (select-frame-set-input-focus (selected-frame)))

(use-package server
  :ensure nil
  :hook (server-switch . my-focus-selected-frame)
  ;; close only the frame, the daemon keeps the buffers;
  ;; M-x save-buffers-kill-emacs quits
  :bind ("C-x C-c" . delete-frame))

(use-package files
  :ensure nil
  :custom
  (backup-directory-alist `(("." . ,(locate-user-emacs-file "backups"))))
  (backup-by-copying t)
  (delete-old-versions t)               ; prune old backups without asking
  (kept-new-versions 6)
  (kept-old-versions 2)
  (version-control t)
  (delete-by-moving-to-trash t)         ; deleted files go to the macOS Trash
  (create-lockfiles nil)                ; no .#file; one daemon, nothing to lock
  (vc-follow-symlinks t)                ; follow symlinks to versioned files
  (auto-save-default t)
  (auto-save-file-name-transforms
   `((".*" ,(locate-user-emacs-file "auto-save/") t)))
  :config
  (make-directory (locate-user-emacs-file "auto-save/") t))

(use-package saveplace
  :ensure nil
  :init (save-place-mode 1))

(use-package savehist
  :ensure nil
  :init (savehist-mode 1))

(use-package recentf
  :ensure nil
  :init (recentf-mode 1))

(use-package autorevert
  :ensure nil
  :init (global-auto-revert-mode 1))    ; reload buffers changed on disk

(use-package trust-manager
  :init (trust-manager-mode 1))         ; remembers trusted directories

(use-package dired
  :ensure nil
  :custom
  (insert-directory-program "gls")
  (dired-listing-switches "-alh --group-directories-first")
  (dired-dwim-target t))

(use-package project
  :ensure nil
  :custom
  (project-vc-extra-root-markers '(".project")))

(load-theme 'modus-vivendi t)

(use-package spacious-padding
  :init (spacious-padding-mode 1))

(use-package doom-modeline
  :custom
  (doom-modeline-buffer-encoding nil)
  ;; the default is computed at load time, under the daemon from a text
  ;; frame (5 px); 22 = font height 20 + 2, also sizes the clock icon
  (doom-modeline-height 22)
  :init (doom-modeline-mode 1))

(use-package time
  :ensure nil
  :custom
  (display-time-24hr-format t)
  (display-time-default-load-average nil)
  :config
  (display-time-mode 1))

(use-package nerd-icons
  :hook (server-after-make-frame . nerd-icons-set-font)
  :config (unless (daemonp) (nerd-icons-set-font)))

(use-package nerd-icons-completion
  :after marginalia
  :config (nerd-icons-completion-mode)
  :hook (marginalia-mode . nerd-icons-completion-marginalia-setup))

(use-package nerd-icons-dired
  :hook (dired-mode . nerd-icons-dired-mode))

(use-package nerd-icons-corfu
  :after corfu
  :config
  (add-to-list 'corfu-margin-formatters #'nerd-icons-corfu-formatter))

(use-package dashboard
  :custom
  (dashboard-banner-logo-title nil)
  (dashboard-startup-banner 'logo)
  (dashboard-center-content t)
  (dashboard-display-icons-p t)
  (dashboard-set-heading-icons t)
  (dashboard-icon-type 'nerd-icons)
  (dashboard-set-file-icons t)
  (dashboard-items '((recents . 5)))
  :config
  (dashboard-setup-startup-hook)
  (when (daemonp)
    (setq initial-buffer-choice (lambda () (get-buffer-create dashboard-buffer-name)))))

(use-package display-line-numbers
  :ensure nil
  :hook ((prog-mode LaTeX-mode) . display-line-numbers-mode))

(use-package hl-line
  :ensure nil
  :init (global-hl-line-mode 1))

(use-package visual-fill-column
  :hook ((LaTeX-mode org-mode) . visual-fill-column-mode)
  :custom
  (visual-fill-column-width 100)
  (visual-fill-column-center-text t)
  (visual-fill-column-fringes-outside-margins nil) ; fringe marks next to the text
  (visual-fill-column-enable-sensible-window-split t))

(use-package paren
  :ensure nil
  :custom
  (show-paren-style 'expression)        ; highlight the whole expression
  (show-paren-delay 0)
  (show-paren-when-point-in-periphery t)) ; also with point near a paren

(use-package rainbow-delimiters
  :hook (prog-mode . rainbow-delimiters-mode))

(use-package ultra-scroll
  :init
  (setq scroll-conservatively 3
        scroll-margin 0)              ; scroll-margin > 0 is not supported
  :config
  (ultra-scroll-mode 1))

(use-package pulsar
  :init (pulsar-global-mode 1)
  :hook (next-error . pulsar-pulse-line)
  :custom
  ;; flash the current line after jumps
  (pulsar-delay 0.055)
  (pulsar-iterations 10))

(use-package goggles                    ; flash the region just edited
  :hook ((prog-mode text-mode) . goggles-mode)
  :config
  (setq-default goggles-pulse t))

(use-package elec-pair
  :ensure nil
  :custom
  (electric-pair-skip-whitespace nil)
  (electric-pair-open-newline-between-pairs t)
  :config
  (electric-pair-mode 1))

(use-package smart-newline
  :hook ((prog-mode LaTeX-mode) . smart-newline-mode))

(use-package smart-hungry-delete
  :bind (([remap backward-delete-char-untabify] . smart-hungry-delete-backward-char)
         ([remap delete-backward-char] . smart-hungry-delete-backward-char)
         ([remap delete-char] . smart-hungry-delete-forward-char))
  :init (smart-hungry-delete-add-default-hooks))

(use-package delete-indentation-comments ; M-^ also joins comment lines
  :vc (:url "https://github.com/slotThe/delete-indentation-comments"))

(use-package ws-butler
  :hook ((prog-mode text-mode) . ws-butler-mode))

(use-package vundo
  :bind ("C-x u" . vundo)
  :custom (vundo-glyph-alist vundo-unicode-symbols))

(use-package expreg
  :bind (("C-=" . expreg-expand)
         ("C-+" . expreg-contract)))

(use-package avy
  :bind (("M-j" . avy-goto-char-timer)
         :map isearch-mode-map
         ("M-j" . avy-isearch)))

(use-package repeat
  :ensure nil
  :init (repeat-mode 1))

(use-package visual-replace
  :demand t
  :config (visual-replace-global-mode 1))

(use-package accent
  :preface
  ;; accent-menu always pops up a menu; accent has no direct insertion.
  (defun my-accent-first (arg)
    "Replace the letter before point by its first accented variant.
German letters come first (see :config).  With prefix ARG, show the
full menu."
    (interactive "P")
    (require 'accent)                   ; accent-lst is not autoloaded
    (if arg
        (accent-menu)
      (if-let* ((variants (cadr (assq (intern (string (char-before)))
                                      (accent-lst)))))
          (progn (delete-char -1) (insert (symbol-name (car variants))))
        (message "No accented characters available"))))
  :bind (("C-c e" . my-accent-first))
  :config
  (dolist (first '((a . ä) (o . ö) (u . ü) (s . ß) (A . Ä) (O . Ö) (U . Ü)))
    (let ((entry (assq (car first) accent-diacritics)))
      (setcar (cdr entry) (cons (cdr first) (delq (cdr first) (cadr entry)))))))

(use-package vertico
  :custom
  (vertico-cycle t)
  :init
  (vertico-mode)
  (vertico-multiform-mode)
  (vertico-reverse-mode)
  :hook
  ;; a typed absolute path replaces the shown directory
  (rfn-eshadow-update-overlay . vertico-directory-tidy)
  :bind
  (:map vertico-map
        ("RET" . vertico-directory-enter)
        ("DEL" . vertico-directory-delete-char)
        ("M-DEL" . vertico-directory-delete-word)))

(use-package orderless
  :custom
  (completion-styles '(orderless partial-completion basic))
  (completion-category-overrides '((file (styles basic partial-completion)))))

(use-package marginalia
  :config (marginalia-mode))

(defun my-consult-flymake (&optional current)
  "Jump to a Flymake diagnostic in the project; with CURRENT, in this buffer only."
  (interactive "P")
  (consult-flymake (not current)))

(use-package consult
  :bind (("C-c M-x" . consult-mode-command)
         ("C-c h" . consult-history)
         ("C-c k" . consult-kmacro)
         ("C-c m" . consult-man)
         ("C-c i" . consult-info)
         ([remap Info-search] . consult-info)
         ("C-x M-:" . consult-complex-command)
         ("C-x b" . consult-buffer)
         ("C-x 4 b" . consult-buffer-other-window)
         ("C-x 5 b" . consult-buffer-other-frame)
         ("C-x t b" . consult-buffer-other-tab)
         ("C-x r b" . consult-bookmark)
         ("C-x p b" . consult-project-buffer)
         ("M-#" . consult-register-load)
         ("M-'" . consult-register-store)
         ("C-M-#" . consult-register)
         ("M-y" . consult-yank-pop)
         ("M-g e" . consult-compile-error)
         ("M-g r" . consult-grep-match)
         ("M-g f" . my-consult-flymake)
         ("M-g g" . consult-goto-line)
         ("M-g M-g" . consult-goto-line)
         ("M-g o" . consult-outline)
         ("M-g m" . consult-mark)
         ("M-g k" . consult-global-mark)
         ("M-g i" . consult-imenu)
         ("M-g I" . consult-imenu-multi)
         ("M-s d" . consult-find)
         ("M-s c" . consult-locate)
         ("M-s g" . consult-grep)
         ("M-s G" . consult-git-grep)
         ("M-s r" . consult-ripgrep)
         ("M-s l" . consult-line)
         ("M-s L" . consult-line-multi)
         ("M-s k" . consult-keep-lines)
         ("M-s u" . consult-focus-lines)
         ("M-s e" . consult-isearch-history)
         :map isearch-mode-map
         ("M-e" . consult-isearch-history)
         ("M-s e" . consult-isearch-history)
         ("M-s l" . consult-line)
         ("M-s L" . consult-line-multi)
         :map minibuffer-local-map
         ("M-s" . consult-history)
         ("M-r" . consult-history))
  :hook (completion-list-mode . consult-preview-at-point-mode)
  :init
  (advice-add #'register-preview :override #'consult-register-window)
  (setq register-preview-delay 0.5)
  (setq xref-show-xrefs-function #'consult-xref
        xref-show-definitions-function #'consult-xref)
  :config
  (consult-customize
   consult-theme :preview-key '(:debounce 0.2 any)
   consult-ripgrep consult-git-grep consult-grep consult-man
   consult-bookmark consult-recent-file consult-xref
   :preview-key '(:debounce 0.4 any))
  (setq consult-narrow-key "<"))

(use-package embark
  :bind
  (("C-." . embark-act)
   ("C-;" . embark-dwim)
   ("C-h B" . embark-bindings))
  :config
  ;; Hide the mode line of the Embark live/completions buffers
  (add-to-list 'display-buffer-alist
               '("\\`\\*Embark Collect \\(Live\\|Completions\\)\\*"
                 nil
                 (window-parameters (mode-line-format . none)))))

(use-package embark-consult
  :hook (embark-collect-mode . consult-preview-at-point-mode))

(use-package corfu
  :custom
  (corfu-cycle t)
  (corfu-auto t)
  (corfu-separator ?\s)                 ; orderless field separator
  (corfu-quit-at-boundary 'separator)   ; keep the popup across a separator
  (corfu-preview-current nil)           ; no inline preview of the candidate
  (corfu-scroll-margin 5)
  (corfu-auto-delay 0.1)
  (corfu-auto-prefix 3)
  :init
  (global-corfu-mode)
  (corfu-popupinfo-mode))

(use-package helpful
  :bind
  (("C-h f" . helpful-callable)
   ("C-h v" . helpful-variable)
   ("C-h k" . helpful-key)
   ("C-h x" . helpful-command)
   ("C-c d" . helpful-at-point)
   ("C-h F" . helpful-function)))

(use-package which-key
  :ensure nil
  :custom
  (which-key-show-early-on-C-h t)       ; prefix, C-h: popup at once
  :init (which-key-mode))

(defun my-open-guide ()
  "Open private/GUIDE.org, the cheat sheet for this configuration."
  (interactive)
  (let ((guide (locate-user-emacs-file "private/GUIDE.org")))
    (unless (file-exists-p guide)
      (user-error "No %s" guide))
    (view-file-other-window guide)))
(keymap-global-set "C-h g" #'my-open-guide)

(use-package flymake
  :ensure nil
  :custom
  (flymake-no-changes-timeout 5)        ; check 5 s after the last change
  :hook ((prog-mode LaTeX-mode) . flymake-mode)
  :bind
  (:map flymake-mode-map
        ("M-n" . flymake-goto-next-error)
        ("M-p" . flymake-goto-prev-error)))

(use-package jinx
  :hook (emacs-startup . global-jinx-mode)
  :bind (("M-$" . jinx-correct)
         ("C-M-$" . jinx-languages))
  :config
  ;; words are accepted if correct in either language
  (setq-default jinx-languages "en_US de_DE")
  (with-eval-after-load 'vertico
    (add-to-list 'vertico-multiform-categories
                 '(jinx grid (vertico-grid-annotate . 20) (vertico-count . 4)))))

(defun my-eglot-latex-stay-out-of-flymake ()
  (setq-local eglot-stay-out-of (cons 'flymake eglot-stay-out-of)))

;; eglot sends `tab-width' as the indent size for formatting; badness
;; uses it instead of its own indent-width.
(defun my-latex-tab-width ()
  (setq-local tab-width LaTeX-indent-level))

(use-package eglot
  :ensure nil
  :custom
  (eglot-events-buffer-config '(:size 0 :format full)) ; no event log
  (eglot-sync-connect nil)              ; connect in the background
  (eglot-connect-timeout nil)
  (eglot-autoshutdown t)
  (eglot-send-changes-idle-time 3)      ; send edits after 3 s idle
  ;; badness would reformat whole blocks while typing
  (eglot-ignored-server-capabilities '(:documentOnTypeFormattingProvider))
  :bind (:map eglot-mode-map
              ("C-c F" . eglot-format)) ; region if active, else buffer
  :hook
  (LaTeX-mode . my-eglot-latex-stay-out-of-flymake)
  (LaTeX-mode . my-latex-tab-width)
  ((LaTeX-mode python-base-mode) . eglot-ensure)
  :config
  (add-to-list 'eglot-server-programs
               '((LaTeX-mode latex-mode) . ("badness" "lsp"))))

(use-package eldoc
  :ensure nil
  :custom
  (eldoc-echo-area-use-multiline-p nil)) ; one line in the echo area

(use-package magit
  :bind (("C-x g" . magit-status)
         ("C-c f" . magit-file-dispatch)))

(use-package diff-hl
  :hook (((prog-mode LaTeX-mode org-mode) . diff-hl-mode)
         (dired-mode . diff-hl-dired-mode)
         (magit-pre-refresh . diff-hl-magit-pre-refresh)
         (magit-post-refresh . diff-hl-magit-post-refresh))
  :config
  (diff-hl-flydiff-mode 1))

(use-package org
  :ensure nil
  :bind (("C-c l" . org-store-link)
         ("C-c a" . org-agenda)
         ("C-c c" . org-capture))
  :custom
  (org-directory "~/org")
  (org-agenda-files '("~/org/"))
  (org-default-notes-file (expand-file-name "~/org/inbox.org"))
  (org-todo-keywords '((sequence "TODO(t)" "WAIT(w@)" "|" "DONE(d)" "CANCELED(c@)")))
  (org-log-done 'time)
  (org-log-into-drawer t)               ; state notes into a LOGBOOK drawer
  (org-agenda-start-on-weekday 1)
  (org-agenda-window-setup 'current-window)
  (org-agenda-restore-windows-after-quit t)
  (org-agenda-remove-tags t)            ; too wide for a split frame
  (org-agenda-custom-commands
   '(("d" "Daily: today, undated TODOs by priority, waiting"
      ((agenda "" ((org-agenda-span 'day)
                   (org-agenda-skip-function '(org-agenda-skip-entry-if 'todo '("WAIT")))))
       (todo "TODO" ((org-agenda-overriding-header "Undated, by priority")
                     (org-agenda-skip-function '(org-agenda-skip-entry-if 'scheduled 'deadline))
                     (org-agenda-sorting-strategy '(priority-down category-keep))
                     (org-super-agenda-groups nil)))
       (todo "WAIT" ((org-agenda-overriding-header "Waiting for")
                     (org-super-agenda-groups nil)))))
     ("r" "Reviews by deadline" agenda ""
      ((org-agenda-files '("~/org/reviews.org"))
       (org-agenda-span 1)
       (org-deadline-warning-days 365)
       (org-agenda-skip-function '(org-agenda-skip-entry-if 'todo '("WAIT")))))))
  ;; TODO and tag lists show the outline path of each entry
  (org-agenda-prefix-format
   '((agenda . " %i %-12:c%?-12t% s")
     (todo . " %i %-12:c %(concat \"[ \"(org-format-outline-path (org-get-outline-path)) \" ] \") ")
     (tags . " %i %-12:c %(concat \"[ \"(org-format-outline-path (org-get-outline-path)) \" ] \") ")
     (search . " %i %-12:c")))
  (org-special-ctrl-a/e t)              ; C-a, C-e skip stars and tags
  (org-insert-heading-respect-content t) ; new heading after the subtree
  (org-pretty-entities t)               ; \alpha shown as α
  (org-use-sub-superscripts '{})        ; only a_{b} is a subscript, not a_b
  (org-startup-indented t)
  (org-capture-templates
   '(("i" "Inbox" entry (file "inbox.org") "* TODO %?\n%U")
     ("l" "Inbox, with link to here" entry (file "inbox.org") "* TODO %?\n%U\n%a")
     ("r" "Review" entry (file "reviews.org") "* TODO %?\nDEADLINE: %^t\n%U")
     ("e" "Event (workshop, conference)" entry (file "events.org") "* %^{What}\n%^t\n%?")))
  (org-refile-targets '((org-agenda-files :maxlevel . 3)))
  (org-refile-use-outline-path 'file)
  (org-outline-path-complete-in-steps nil) ; complete the whole path at once
  (org-refile-allow-creating-parent-nodes 'confirm))

(use-package org-super-agenda
  :after org-agenda
  :custom
  (org-super-agenda-groups
   '((:name "Today" :time-grid t :date today :scheduled today)
     (:name "Overdue" :deadline past :scheduled past)
     (:name "Due soon" :deadline future)
     (:auto-category t)))
  :config
  (org-super-agenda-mode 1))

(use-package org-modern
  :hook ((org-mode . org-modern-mode)
         (org-agenda-finalize . org-modern-agenda))
  :custom
  (org-modern-fold-stars '(("▶" . "▼") ("▷" . "▽") ("⏵" . "⏷") ("▹" . "▿") ("▸" . "▾")))
  ;; Priorities as words; B, the default, is hidden.  Theme faces, not
  ;; red, which TODO already uses.
  (org-modern-priority
   `((?A . ,(propertize " high " 'face '(:inherit (warning org-modern-label)
                                         :weight semibold :inverse-video t)))
     (?B . "")
     (?C . ,(propertize " low " 'face '(:inherit (shadow org-modern-label)
                                        :weight semibold :inverse-video t))))))

(use-package org-modern-indent
  :vc (:url "https://github.com/jdtsmith/org-modern-indent.git" :rev :newest)
  :after org-modern
  :config
  (add-hook 'org-mode-hook #'org-modern-indent-mode 90)) ; late in the hook

(use-package org-sticky-header
  :hook (org-mode . org-sticky-header-mode))

(use-package org-appear
  :hook (org-mode . org-appear-mode)
  :custom
  (org-appear-delay 1)
  (org-appear-autoentities t)
  (org-appear-autosubmarkers t))

(use-package tex
  :ensure auctex
  :defer t
  :custom
  ;; parse documents for macros, labels and packages, cache the result
  (TeX-auto-save t)
  (TeX-auto-save-aggregate t)
  (TeX-parse-self t)
  (TeX-auto-untabify t)                 ; tabs to spaces on save
  (TeX-complete-expert-commands t)      ; complete rarely used macros too
  (TeX-insert-macro-default-style 'mandatory-args-only) ; C-u C-c RET: all
  (TeX-save-query nil)
  (TeX-master nil)
  (TeX-source-correlate-start-server t) ; inverse search from the viewer
  (TeX-view-program-list
   '(("Skim" "/Applications/Skim.app/Contents/SharedSupport/displayline %n %o %b")
     ("Preview" "open -a Preview.app %o")))
  (TeX-view-program-selection
   '((output-dvi "open") (output-pdf "Skim") (output-html "open"))))

(defun my-latex-theorem-environments ()
  (LaTeX-add-environments
   '("theorem" LaTeX-env-label)
   '("lemma" LaTeX-env-label)
   '("corollary" LaTeX-env-label)
   '("proposition" LaTeX-env-label)
   '("definition" LaTeX-env-label)
   '("remark" LaTeX-env-label)
   '("assumption" LaTeX-env-label))
  ;; LaTeX-label-alist is buffer-local, hence set here and not globally
  (dolist (label '(("theorem" . "thm:") ("lemma" . "lem:") ("corollary" . "cor:")
                   ("proposition" . "prop:") ("definition" . "def:")
                   ("remark" . "rem:") ("assumption" . "ass:")))
    (add-to-list 'LaTeX-label-alist label)))

;; No built-in one-sentence-per-line fill in AUCTeX, hence this advice.
;; All LaTeX filling (M-q, C-c C-q C-p/e/s/r, fill-region) goes through it.
(defun my-LaTeX-fill-sentences (fill &optional justify)
  "Fill the current paragraph with one sentence per line."
  (if (TeX-in-commented-line)
      (funcall fill justify)              ; comment paragraphs: fill normally
    (prog1 (let ((fill-column most-positive-fixnum)) ; fill-paragraph needs
             (funcall fill justify))                 ; the non-nil result
      ;; bibitems: one line each, no breaks after initials or abbreviations
      (unless (equal (LaTeX-current-environment) "thebibliography")
        (save-excursion
          (let ((end (progn (LaTeX-forward-paragraph) (point-marker))))
            (LaTeX-backward-paragraph)
            (while (progn (forward-sentence) (< (point) end))
              ;; skip environments AUCTeX does not fill (align, tabular, ...)
              (unless (or (eolp) (TeX-in-comment)
                          (assoc (LaTeX-current-environment)
                                 LaTeX-indent-environment-list))
                (delete-horizontal-space)
                (newline-and-indent)))))))))
(advice-add 'LaTeX-fill-paragraph :around #'my-LaTeX-fill-sentences)

(use-package latex
  :ensure nil
  :custom
  (LaTeX-electric-left-right-brace t)   ; \left( inserts \right)
  ;; Workaround for an AUCTeX bug (present in 14.2.1): with the default, filling a
  ;; comment line with inline math longer than fill-column loops forever,
  ;; inserting empty "%" lines.  Costs nothing here (prose is filled one
  ;; sentence per line); revisit once fixed upstream.
  (LaTeX-fill-break-at-separators nil)
  ;; chktex warnings switched off: 3 (enclose parenthesis in {}),
  ;; 8 (dash length), 9 (mismatched brackets), 17 (unequal numbers of ( and )
  ;; or [ and ] in the file, as with half-open intervals), 24 (space before
  ;; \label, e.g. on the line after \begin{theorem}), 25 (put this in {})
  (LaTeX-flymake-chktex-options '("-n3" "-n8" "-n9" "-n17" "-n24" "-n25"))
  :hook
  (LaTeX-mode . TeX-source-correlate-mode)
  (LaTeX-mode . prettify-symbols-mode)
  (LaTeX-mode . my-latex-theorem-environments)
  :bind (:map LaTeX-mode-map ("<backtab>" . indent-for-tab-command))
  :config
  (dolist (env '("table" "table*"))
    (add-to-list 'LaTeX-indent-environment-list (list env))))

(use-package expreg-latex
  :ensure nil
  :load-path "lisp"
  :hook (LaTeX-mode . expreg-latex-setup))

(use-package reftex
  :ensure nil
  :hook
  (LaTeX-mode . turn-on-reftex)
  (reftex-mode . reftex-isearch-minor-mode)
  :custom
  (reftex-plug-into-AUCTeX t)
  (reftex-label-alist
   '(("theorem" ?h "thm:" "~\\ref{%s}" t ("theorem"))
     ("lemma" ?l "lem:" "~\\ref{%s}" t ("lemma"))
     ("corollary" ?c "cor:" "~\\ref{%s}" t ("corollary"))
     ("proposition" ?p "prop:" "~\\ref{%s}" t ("proposition"))
     ("definition" ?d "def:" "~\\ref{%s}" t ("definition"))
     ("remark" ?r "rem:" "~\\ref{%s}" t ("remark"))
     ("assumption" ?a "ass:" "~\\ref{%s}" t ("assumption"))
     AMSTeX))
  (reftex-cite-prompt-optional-args t)
  (reftex-ref-macro-prompt nil)
  (reftex-insert-label-flags '("s" "sftienNhlcpdra"))
  :bind
  (:map reftex-mode-map
        ("C-c )" . my-consult-reftex-insert-reference)
        ("C-c [" . my-insert-citation)
        ("M-g l" . consult-reftex-goto-label)))

;; Workaround: consult-reftex also lists labels in comments, which RefTeX's
;; own menu hides (SHOW-COMMENTED in `reftex-label-menu-flags').  Drop once
;; consult-reftex issue #18 is fixed:
;; https://github.com/karthink/consult-reftex/issues/18
(defun my-consult-reftex-drop-commented (candidates)
  "Remove labels that RefTeX found in comments from CANDIDATES.
A candidate carries its entry's context string, which identifies the
entry also when a label exists both in a comment and outside."
  (if (nth 5 reftex-label-menu-flags)
      candidates
    (let ((docstruct (symbol-value reftex-docstruct-symbol)))
      (mapcar (lambda (group)
                (cons (car group)
                      (seq-remove
                       (lambda (label)
                         (let ((context (get-text-property 0 'reftex-annotation label)))
                           (nth 4 (if context
                                      (seq-find (lambda (e) (and (stringp (car e))
                                                                 (eq (nth 2 e) context)))
                                                docstruct)
                                    (assoc label docstruct)))))
                       (cdr group))))
              candidates))))

(use-package consult-reftex
  :vc (:url "https://github.com/karthink/consult-reftex.git" :rev :newest)
  :defer t
  :custom
  (consult-reftex-preferred-style-order '("\\zcref" "\\cref" "\\ref"))
  :config
  (advice-add 'consult-reftex--label-candidates :filter-return
              #'my-consult-reftex-drop-commented))

;; AUCTeX has no zref-clever style; this hook registers its reference
;; macros and a RefTeX reference style, as AUCTeX's cleveref.el does.
;; Labels stay \label (zref-clever's labelhook sets a \zlabel too).
;; Drop this once AUCTeX ships a zref-clever style.
(with-eval-after-load 'reftex-vars
  (add-to-list 'reftex-ref-style-alist
               '("Zref-clever" "zref-clever"
                 (("\\zcref" ?z) ("\\zcpageref" ?Z)))
               t))

(with-eval-after-load 'latex
  (TeX-add-style-hook
   "zref-clever"
   (lambda ()
     (TeX-add-symbols
      '("zcref" ["Options"] TeX-arg-ref)
      '("zcpageref" ["Options"] TeX-arg-ref)
      '("zcsetup" t))
     (when (and (fboundp 'font-latex-add-keywords)
                (eq TeX-install-font-lock 'font-latex-setup))
       (font-latex-add-keywords '(("zcref" "*[{") ("zcpageref" "*[{"))
                                'reference)
       (font-latex-add-keywords '(("zcsetup" "{")) 'function))
     (and LaTeX-reftex-ref-style-auto-activate
          (fboundp 'reftex-ref-style-activate)
          (reftex-ref-style-activate "Zref-clever")))
   TeX-dialect))

;; consult-reftex has no option for a tie or space before the macro, hence this wrapper.
(defun my-consult-reftex-insert-reference (&optional arg)
  "Like `consult-reftex-insert-reference', with a separator before the macro.
\\ref, \\eqref, \\pageref get ~, \\cref, \\Cref, \\zcref a space, unless
preceded by whitespace, ~ or an opening bracket.  With ARG, rescan the
document first (consult-reftex's own ARG is a no-op)."
  (interactive "P")
  (when arg (reftex-parse-all))
  (when-let* ((ref (consult-reftex-insert-reference arg t)))
    (unless (memq (char-before) '(nil ?\s ?\t ?\n ?~ ?\( ?\[ ?{))
      (cond ((string-match-p "\\`\\\\\\(?:eq\\|page\\)?ref{" ref) (insert "~"))
            ((string-match-p "\\`\\\\\\(?:[cC]\\|zc\\)ref{" ref) (insert " "))))
    (insert (substring-no-properties ref))))

;; Neither citar nor RefTeX can add the ~ or fall back to an inline
;; thebibliography, hence this command; drop the ~ part if citar gets an option.
(defun my-insert-citation ()
  "Cite with RefTeX in documents with \\begin{thebibliography}, else with citar.
Put a ~ before a new citation that directly follows a word."
  (interactive)
  (let ((start (point-marker))
        (tie (not (or (bolp)
                      (memq (preceding-char) '(?\s ?\t ?\n ?~ ?\())
                      (string-match-p "cite" (or (TeX-current-macro) ""))))))
    (if (eq (reftex-bib-or-thebib) 'thebib)
        (call-interactively #'reftex-citation)
      (call-interactively #'citar-insert-citation))
    (when (and tie (/= (point) start))
      (save-excursion (goto-char start) (insert "~")))))

(use-package citar
  :hook (LaTeX-mode . citar-capf-setup)
  :config
  ;; mark entries already cited in the document
  (setq citar-indicators
        (list (citar-indicator-create
               :symbol (nerd-icons-faicon "nf-fa-circle_o" :face 'nerd-icons-green)
               :function #'citar-is-cited
               :padding "  "
               :tag "is:cited"))))

(use-package citar-embark
  :after (citar embark)
  :no-require
  :config (citar-embark-mode))

(use-package bib-capf
  :vc (:url "https://github.com/apc/bib-capf.git" :rev :newest)
  :hook (bibtex-mode . bib-capf-setup)
  :custom
  (bib-capf-source 'citar))

(defun my-cdlatex-math-modify-in-math (arg)
  "Run `cdlatex-math-modify' in math, insert a plain apostrophe in text.
In math, \\='* gives ^* (cdlatex's modifiers only wrap the object before
point; for an unknown key it inserts both characters)."
  (interactive "P")
  (if (texmathp)
      (progn
        (cdlatex-math-modify arg)
        (when (looking-back "'\\*" (- (point) 2))
          (delete-char -2)
          (insert "^*")))
    (self-insert-command (prefix-numeric-value arg))))

(use-package cdlatex
  :after latex
  :hook (LaTeX-mode . turn-on-cdlatex)
  :custom
  (cdlatex-takeover-parenthesis nil)
  (cdlatex-takeover-dollar nil)
  (cdlatex-sub-super-scripts-outside-math-mode nil)
  (cdlatex-math-modify-alist '((?B "\\mathbb" nil t nil nil)
                               (?k "\\mathfrak" nil t nil nil)))
  ;; eq* inserts equation*, which has no template; the generic fallback
  ;; doesn't indent \end.  Drop once cdlatex handles this, see
  ;; https://github.com/cdominik/cdlatex/issues/82
  (cdlatex-env-alist
   '(("equation*" "\\begin{equation*}\n?\n\\end{equation*}" nil)))
  :bind (:map cdlatex-mode-map ("'" . my-cdlatex-math-modify-in-math)))

(defun my-math-delimiters-insert ()
  "Step over a closing $ like electric-pair does, else `math-delimiters-insert'.
Hack: math-delimiters has no option for this."
  (interactive)
  (if (and (eq (char-after) ?$)
           (not (eq (char-before) ?$))   ; empty $|$ keeps toggling to display
           (texmathp))
      (forward-char)
    (math-delimiters-insert)))

(use-package math-delimiters
  :vc (:url "https://github.com/oantolin/math-delimiters")
  :defer t
  :init
  ;; bind when AUCTeX loads (a :bind :map would wait for math-delimiters)
  (with-eval-after-load 'latex
    (keymap-set LaTeX-mode-map "$" #'my-math-delimiters-insert))
  :custom
  (math-delimiters-inline '("$" . "$"))
  (math-delimiters-display '("\\begin{equation*}" . "\\end{equation*}"))
  (math-delimiters-compressed-display-math nil))

;; Workaround: snippets expand inside self-insert-command, so corfu-auto
;; takes the expansion (;;e → \varepsilon) for typing and pops up.  Drop
;; once aas or corfu has an option for this.
(defun my-aas-expansion-is-not-typing ()
  (setq this-command 'aas-expand-snippet))

(use-package aas
  :hook (LaTeX-mode . aas-activate-for-major-mode)
  :config
  (add-hook 'aas-post-snippet-expand-hook #'my-aas-expansion-is-not-typing))

(use-package laas
  :hook (LaTeX-mode . laas-mode)
  :custom
  (laas-enable-auto-space nil)          ; ;a → \alpha, like cdlatex's `a
  :config
  ;; a nil expansion disables a snippet
  (aas-set-snippets 'laas-mode
    "sin" nil
    "cos" nil
    "tan" nil
    "cot" nil
    "csc" nil
    "min" nil
    "max" nil
    "star" nil
    "||" nil)
  (aas-set-snippets 'laas-mode
    :cond #'laas-mathp
    "coleq" "\\coloneq"
    "eqcol" "\\eqcolon")
  (aas-set-snippets 'laas-mode
    :cond (lambda () (and (laas-mathp) (not (eq (char-before) ?\\))))
    "qq" "\\quad"
    "QQ" "\\qquad"                      ; replaces laas's QQ → \QQ
    "RR" "\\R")                         ; laas: \RR
  ;; Typed \langle, \lvert, \lVert get their partner, sized like a preceding
  ;; \bigl etc.  AUCTeX does this only for C-c RET.
  (defun my-laas-insert-left-brace ()
    (interactive)
    (insert aas-transient-snippet-key)
    (TeX-arg-insert-right-brace-maybe nil))
  (aas-set-snippets 'laas-mode
    :cond #'laas-mathp
    "\\langle" #'my-laas-insert-left-brace
    "\\lvert" #'my-laas-insert-left-brace
    "\\lVert" #'my-laas-insert-left-brace)
  ;; ;-symbols from cdlatex's table instead of laas's copy of it, and with
  ;; cdlatex's $…$ outside math.
  (with-eval-after-load 'cdlatex
    (cl-loop for (key _) on (cddr laas-basic-snippets) by #'cddr
             when (and (stringp key) (string-prefix-p ";" key))
             do (aas-set-snippets 'laas-mode key nil))
    (dolist (snippet (cl-loop for (char . symbols) in cdlatex-math-symbol-alist-comb
                              append (cl-loop for symbol in symbols
                                              for level from 1
                                              when (and (stringp symbol)
                                                        (not (string-empty-p symbol)))
                                              collect (cons (concat (make-string level ?\;)
                                                                    (string char))
                                                            symbol))))
      (let ((symbol (cdr snippet)))
        (aas-set-snippets 'laas-mode (car snippet)
          (lambda ()
            (interactive)
            (cdlatex-ensure-math)
            (insert symbol)
            (when (string-search "?" symbol) (cdlatex-position-cursor))))))
    ;; Deviations from cdlatex's table; they must come after the loop above,
    ;; which regenerates every ;-key.
    (aas-set-snippets 'laas-mode
      :cond #'laas-mathp
      ";\\" nil                         ; x;\L must stay a semicolon
      ";-" "\\setminus"))                ; cdlatex: \leftrightarrow
  ;; Digits: laas's auto-subscripts, plus a doubled digit after a macro
  ;; (\alpha11 → \alpha_1).  aas keeps snippets in a tree, so "11" cannot
  ;; coexist with laas's "1"; these replace laas's digit snippets instead.
  (defun my-laas-script-condition ()
    (or (laas-auto-script-condition)
        (and (laas-mathp)
             (looking-back (concat "\\\\[A-Za-z]+"
                                   (regexp-quote (this-command-keys)))
                           (line-beginning-position))
             'macro-sub)))
  (defun my-laas-insert-script (s)
    (interactive (list (this-command-keys)))
    (if (eq aas-transient-snippet-condition-result 'macro-sub)
        (progn (delete-char -1) (insert "_" s))
      (laas-insert-script s)))
  (apply #'aas-set-snippets 'laas-mode
         :cond #'my-laas-script-condition
         (cl-loop for d from 0 to 9
                  append (list (number-to-string d) #'my-laas-insert-script))))

(defun my-cont-latexmk-report-all-buffers (orig-fun &rest args)
  "Run the timer function ORIG-FUN in every buffer, not only the current one."
  (dolist (buf (buffer-list))
    (with-current-buffer buf
      (apply orig-fun args))))

(defun my-cont-latexmk-reconnect ()
  "Turn the mode back on if this buffer is still subscribed to a latexmk."
  (when-let* ((comp-buf (get-buffer (auctex-cont-latexmk--compilation-buffer-name))))
    (when (memq (current-buffer)
                (buffer-local-value 'auctex-cont-latexmk--subscribed-buffers comp-buf))
      (auctex-cont-latexmk-turn-on))))

(use-package auctex-cont-latexmk
  :vc (:url "https://github.com/ultronozm/auctex-cont-latexmk.el" :rev :newest)
  :after latex
  :bind (:map LaTeX-mode-map ("C-c k" . auctex-cont-latexmk-toggle))
  :custom
  (auctex-cont-latexmk-retained-flymake-backends
   '(LaTeX-flymake eglot-flymake-backend))
  :config
  (add-hook 'LaTeX-mode-hook #'my-cont-latexmk-reconnect 90)
  (advice-add 'auctex-cont-latexmk--timer-function
              :around #'my-cont-latexmk-report-all-buffers))

(use-package tex-fold
  :ensure nil
  :hook (LaTeX-mode . TeX-fold-mode)
  :custom
  (TeX-fold-type-list '(env macro))
  (TeX-fold-auto-reveal t)
  (TeX-fold-preserve-comments t)
  :config
  (add-to-list 'TeX-fold-macro-spec-list '("[r]" ("cref" "Cref" "zcref" "autoref"))))

(add-hook 'LaTeX-mode-hook #'TeX-fold-buffer 90)

(use-package auctex-label-numbers
  :after latex
  :config
  ;; Without a label, as in \refcheckize{\cref}, leave the macro unfolded.
  (defun auctex-label-numbers-cref-display (&optional label &rest _args)
    (if label (auctex-label-numbers-ref-helper label "r") 'abort))
  (defalias 'auctex-label-numbers-Cref-display #'auctex-label-numbers-cref-display)
  (defalias 'auctex-label-numbers-zcref-display #'auctex-label-numbers-cref-display)
  (setq auctex-label-numbers-macro-list
        (append auctex-label-numbers-macro-list '("cref" "Cref" "zcref")))
  (auctex-label-numbers-mode 1))

(defvar-local my-label-numbers--aux-time nil)
(defun my-label-numbers-refresh-folds (&rest _)
  (when (bound-and-true-p TeX-fold-mode)
    (let ((time (file-attribute-modification-time
                 (file-attributes (TeX-master-output-file "aux")))))
      (when (and time (not (equal time my-label-numbers--aux-time)))
        (setq my-label-numbers--aux-time time)
        (TeX-fold-buffer)
        ;; keep the line being edited unfolded, so completion sees its text
        (TeX-fold-clearout-region (line-beginning-position)
                                  (line-end-position))))))
(with-eval-after-load 'auctex-cont-latexmk
  (advice-add 'auctex-cont-latexmk-send-report :after #'my-label-numbers-refresh-folds))

(use-package latex-unused-macros
  :ensure nil
  :load-path "lisp"
  :commands latex-unused-macros)

(use-package python
  :ensure nil
  :defer t
  :custom
  (treesit-enabled-modes '(python-ts-mode))
  (python-indent-guess-indent-offset-verbose nil))

(defun my-python-format-on-save ()
  (when (derived-mode-p 'python-base-mode)
    (if (eglot-managed-p)
        (add-hook 'before-save-hook #'eglot-format-buffer nil t)
      (remove-hook 'before-save-hook #'eglot-format-buffer t))))
(add-hook 'eglot-managed-mode-hook #'my-python-format-on-save)

(with-eval-after-load 'eglot
  (setq-default eglot-workspace-configuration
                '(:pylsp (:plugins (:ruff (:enabled t :formatEnabled t)
                                    :pyflakes (:enabled :json-false)
                                    :pycodestyle (:enabled :json-false)
                                    :mccabe (:enabled :json-false)
                                    :flake8 (:enabled :json-false)
                                    :autopep8 (:enabled :json-false)
                                    :yapf (:enabled :json-false))))))

(use-package envrc
  :hook (after-init . envrc-global-mode))

(provide 'init)
;;; init.el ends here
