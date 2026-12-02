;;; latex-unused-macros.el --- List unused macros of a LaTeX document  -*- lexical-binding: t -*-

;; SPDX-License-Identifier: GPL-3.0-or-later

;;; Commentary:

;; `latex-unused-macros' lists macros, environments and theorems that a
;; document defines but never uses, also those used only by unused ones.
;; It reads the master file, \input and \include files and packages in
;; the same folder.  In the list, RET visits a definition, c comments it
;; out (or those in the region), C all of them, g searches again.  Files
;; are changed only after confirmation and not saved.  C leaves out
;; packages and \def etc., which may redefine a macro of a package.
;;
;; It is a text search, so it knows neither conditionals nor verbatim,
;; and a \def that changes a macro of a package looks unused.  Redefined
;; macros (\renewcommand) are not listed.  Second opinion: the LaTeX
;; package cmdtrack, loaded after all other packages.
;;
;; Requires AUCTeX and refactor.el (Emacs 32).

;;; Code:

(require 'cl-lib)
(require 'compile)
(require 'refactor)
(declare-function TeX-master-file "tex")

(defconst latex-unused-macros--arguments
  '(("newcommand" . 1) ("providecommand" . 1) ("DeclareRobustCommand" . 1)
    ("renewcommand" . 1)
    ("NewDocumentCommand" . 2) ("DeclareDocumentCommand" . 2)
    ("ProvideDocumentCommand" . 2) ("RenewDocumentCommand" . 2)
    ("NewExpandableDocumentCommand" . 2)
    ("DeclareMathOperator" . 1)
    ("DeclarePairedDelimiter" . 2) ("DeclarePairedDelimiterX" . 3)
    ("DeclarePairedDelimiterXPP" . 5)
    ("def" . def) ("gdef" . def) ("edef" . def) ("xdef" . def)
    ("newenvironment" . 2) ("renewenvironment" . 2)
    ("NewDocumentEnvironment" . 3) ("RenewDocumentEnvironment" . 3)
    ("newtheorem" . 1) ("declaretheorem" . 0))
  "Defining macros and the number of their arguments after the name.
The symbol `def' stands for a parameter text and one argument.")

(defconst latex-unused-macros--syntax-table
  (let ((st (make-char-table 'syntax-table (string-to-syntax "_"))))
    (modify-syntax-entry ?{ "(}" st)
    (modify-syntax-entry ?} "){" st)
    (modify-syntax-entry ?\\ "\\" st)
    st)
  "Syntax table in which only braces group.")

(cl-defstruct (latex-unused-macros--def (:conc-name latex-unused-macros--def-))
  name macro file line text uses beg end source)

(defun latex-unused-macros--def-renew (def)
  "Return non-nil if DEF redefines an existing macro."
  (string-prefix-p "renew" (latex-unused-macros--def-macro def) t))

(defun latex-unused-macros--insert (file)
  "Insert the text of FILE, with unsaved changes, and blank its comments.
Return the text with its comments."
  (let ((buf (find-buffer-visiting file)))
    (if buf
        (insert (with-current-buffer buf
                  (save-restriction
                    (widen)
                    (buffer-substring-no-properties (point-min) (point-max)))))
      (insert-file-contents file)))
  (prog1 (buffer-string)
    (goto-char (point-min))
    (while (re-search-forward "\\\\.\\|%.*" nil t)
      (when (eq (char-after (match-beginning 0)) ?%)
        (replace-match (make-string (- (match-end 0) (match-beginning 0)) ?\s)
                       t t)))))

(defun latex-unused-macros--subfiles (dir)
  "Return the existing files that the current buffer loads from DIR."
  (let (files)
    (goto-char (point-min))
    (while (re-search-forward
            (concat "\\\\\\(?:\\(?:input\\|include\\|subfile\\)"
                    "\\(?:[ \t]*{\\([^}]+\\)}\\|[ \t]+\\([^][ \t\n{}\\]+\\)\\)"
                    "\\|\\(?:usepackage\\|RequirePackage\\)[ \t\n]*"
                    "\\(?:\\[[^]]*\\][ \t\n]*\\)?{\\([^}]+\\)}\\)")
            nil t)
      (let* ((packages (match-string 3))
             (names (if packages
                        (mapcar (lambda (p) (concat p ".sty"))
                                (split-string packages "[, \t\n]+" t))
                      (let ((name (string-trim (or (match-string 1)
                                                   (match-string 2)))))
                        (list (concat name ".tex") name)))))
        (dolist (name names)
          (let ((file (expand-file-name name dir)))
            (when (file-regular-p file) (push file files))))))
    (nreverse files)))

(defun latex-unused-macros--skip-optional ()
  "Skip whitespace and bracket arguments after point."
  (while (progn (skip-chars-forward " \t\n")
                (eq (char-after) ?\[))
    (forward-char)
    (while (not (memq (char-after) '(?\] nil)))
      (cond ((eq (char-after) ?{) (forward-sexp))
            (t (forward-char))))
    (or (eobp) (forward-char))))

(defun latex-unused-macros--skip-argument ()
  "Skip one argument: a group, a macro or a character."
  (latex-unused-macros--skip-optional)
  (cond ((eq (char-after) ?{) (forward-sexp))
        ((looking-at "\\\\\\(?:[A-Za-z@]+\\|.\\)") (goto-char (match-end 0)))
        ((not (eobp)) (forward-char))))

(defun latex-unused-macros--parse-definition (macro)
  "Parse the definition after point, made with MACRO.
Return (NAME NAME-START END COMPLETE), or nil if it has no literal name."
  (let ((args (cdr (assoc macro latex-unused-macros--arguments)))
        (env (string-match-p "environment\\|Environment\\|theorem" macro)))
    (when (eq (char-after) ?*) (forward-char))
    (if (equal macro "declaretheorem")
        (ignore-errors (latex-unused-macros--skip-optional))
      (skip-chars-forward " \t\n"))
    (when (looking-at (if env "{[ \t]*\\([^}\\#]+?\\)[ \t]*}"
                        (if (eq args 'def) "\\(\\\\[A-Za-z@]+\\)"
                          "{?[ \t]*\\(\\\\[A-Za-z@]+\\)[ \t]*}?")))
      (let ((name (match-string-no-properties 1))
            (start (match-beginning 1))
            complete)
        (goto-char (match-end 0))
        (ignore-errors
          (if (eq args 'def)
              (progn (skip-chars-forward "^{") (forward-sexp))
            (dotimes (_ args) (latex-unused-macros--skip-argument))
            ;; \newtheorem{lemma}[theorem]{Lemma}: include [theorem]
            (when (equal macro "newtheorem")
              (latex-unused-macros--skip-optional)
              (skip-chars-backward " \t\n")))
          (setq complete t))
        (list name start (point) complete)))))

(defun latex-unused-macros--scan (file list-definitions source)
  "Return (DEFINITIONS . ROOT-USES) of the current buffer, visiting FILE.
SOURCE is the text of FILE including its comments.
Uses within a definition are stored there.  Without LIST-DEFINITIONS,
treat everything as use."
  (let (defs open roots names)
    (goto-char (point-min))
    (cl-flet ((use (name pos)
                (while (and open (>= pos (cdar open))) (pop open))
                (if open
                    (push name (latex-unused-macros--def-uses (caar open)))
                  (push name roots))))
      (while (re-search-forward
              (concat "\\\\\\(?:begin[ \t]*{\\([^}]+\\)}"
                      "\\|csname[ \t]*\\([A-Za-z@]+\\)[ \t]*\\\\endcsname"
                      "\\|\\([A-Za-z@]+\\)\\|[^A-Za-z@]\\)")
              nil t)
        (let ((env (match-string-no-properties 1))
              (cs (match-string-no-properties 2))
              (macro (match-string-no-properties 3))
              (pos (match-beginning 0))
              (end (match-end 0)))
          (cond
           (env (use env pos))
           (cs (use (concat "\\" cs) pos))
           ((null macro))
           ((memq pos names))           ; the name being defined
           ((and list-definitions (assoc macro latex-unused-macros--arguments))
            (let ((parsed (latex-unused-macros--parse-definition macro)))
              (when parsed
                (while (and open (>= pos (cdar open))) (pop open))
                (let ((def (make-latex-unused-macros--def
                            :name (car parsed)
                            :macro macro
                            :beg pos
                            :end (and (nth 3 parsed) (nth 2 parsed))
                            :source (substring source (1- pos)
                                               (1- (nth 2 parsed)))
                            :file file
                            :line (line-number-at-pos pos)
                            :text (string-trim
                                   (progn (goto-char pos)
                                          (buffer-substring-no-properties
                                           (line-beginning-position)
                                           (line-end-position)))))))
                  (push def defs)
                  (push (cons def (nth 2 parsed)) open)
                  (push (cadr parsed) names)
                  ;; [theorem] or sibling=theorem refers to an environment
                  (when (string-match-p "theorem" macro)
                    (goto-char pos)
                    (while (re-search-forward "[A-Za-z@*]+" (nth 2 parsed) t)
                      (unless (equal (match-string 0) (car parsed))
                        (push (match-string-no-properties 0)
                              (latex-unused-macros--def-uses def)))))))
              (goto-char end)))
           (t
            (use (concat "\\" macro) pos)
            ;; Outside packages, \foo@ is \foo followed by @.
            (when (string-match "\\`[A-Za-z]+@" macro)
              (use (concat "\\" (substring macro 0 (1- (match-end 0)))) pos))
            ;; \foo and \endfoo are also how definitions run environments
            (use macro pos)
            (when (string-prefix-p "end" macro)
              (use (substring macro 3) pos)))))))
    (cons (nreverse defs) roots)))

(defun latex-unused-macros--collect (master)
  "Return (DEFINITIONS . ROOT-USES) of the document with file MASTER."
  (let ((dir (file-name-directory master))
        (todo (list master))
        (bbl (concat (file-name-sans-extension master) ".bbl"))
        seen defs roots)
    (cl-flet ((scan (file list-definitions)
                (with-temp-buffer
                  (set-syntax-table latex-unused-macros--syntax-table)
                  (setq-local parse-sexp-ignore-comments nil)
                  (setq case-fold-search nil)
                  (let ((source (latex-unused-macros--insert file)))
                    (when list-definitions
                      (setq todo (append (latex-unused-macros--subfiles dir)
                                         todo)))
                    (let ((result (latex-unused-macros--scan
                                   file list-definitions source)))
                      (setq defs (append defs (car result))
                            roots (append (cdr result) roots)))))))
      (while todo
        (let ((file (pop todo)))
          (unless (member file seen)
            (push file seen)
            (scan file t))))
      ;; Titles in the bibliography may use macros, too.
      (when (file-readable-p bbl) (scan bbl nil)))
    (cons defs roots)))

(defun latex-unused-macros--unused (defs roots)
  "Return those of DEFS that cannot be reached from the names in ROOTS."
  (let ((by-name (make-hash-table :test #'equal))
        (used (make-hash-table :test #'equal))
        (todo roots))
    (dolist (def defs)
      (push def (gethash (latex-unused-macros--def-name def) by-name)))
    ;; A redefinition of a macro from a package is always in use.
    (maphash (lambda (name group)
               (when (cl-every #'latex-unused-macros--def-renew group)
                 (push name todo)))
             by-name)
    (while todo
      (let ((name (pop todo)))
        (unless (gethash name used)
          (puthash name t used)
          (dolist (def (gethash name by-name))
            (setq todo (append (latex-unused-macros--def-uses def) todo))))))
    (cl-remove-if (lambda (def)
                    (or (latex-unused-macros--def-renew def)
                        (gethash (latex-unused-macros--def-name def) used)))
                  defs)))

;;; List

(defvar-local latex-unused-macros--master nil
  "Master file of the document that the list belongs to.")

(defvar-keymap latex-unused-macros-list-mode-map
  :parent compilation-mode-map
  "g" #'revert-buffer
  "c" #'latex-unused-macros-comment
  "C" #'latex-unused-macros-comment-all)

(define-compilation-mode latex-unused-macros-list-mode "Unused-Macros"
  "List of unused macros.

\\{latex-unused-macros-list-mode-map}"
  (setq-local revert-buffer-function
              (lambda (&rest _) (latex-unused-macros--list))))

(defun latex-unused-macros--list ()
  "Fill the current list buffer."
  (let* ((master latex-unused-macros--master)
         (dir (file-name-directory master))
         (collected (latex-unused-macros--collect master))
         (unused (latex-unused-macros--unused (car collected) (cdr collected)))
         (line (line-number-at-pos))
         (inhibit-read-only t))
    (erase-buffer)
    (insert (format "%d unused in %s\n\n" (length unused)
                    (file-name-nondirectory master)))
    (dolist (def unused)
      (insert (propertize
               (format "%s:%d: %s\n"
                       (file-relative-name
                        (latex-unused-macros--def-file def) dir)
                       (latex-unused-macros--def-line def)
                       (latex-unused-macros--def-text def))
               'latex-unused-macros-def def)))
    (goto-char (point-min))
    (forward-line (1- line))))

(defun latex-unused-macros--listed (beg end)
  "Return the definitions listed between BEG and END."
  (save-excursion
    (goto-char beg)
    (let (defs)
      (while (progn
               (push (get-text-property (line-beginning-position)
                                        'latex-unused-macros-def)
                     defs)
               (and (zerop (forward-line)) (< (point) end))))
      (delq nil (nreverse defs)))))

(defun latex-unused-macros--edit (def)
  "Return the edit that comments out DEF in the current buffer.
Return nil if the text has changed or if DEF shares a line with other
code."
  (let ((beg (latex-unused-macros--def-beg def))
        (end (latex-unused-macros--def-end def)))
    (save-excursion
      (save-restriction
        (widen)
        (when (and end (<= end (point-max))
                   (equal (buffer-substring-no-properties beg end)
                          (latex-unused-macros--def-source def))
                   (progn (goto-char beg)
                          (skip-chars-backward " \t")
                          (bolp))
                   (progn (goto-char end)
                          (looking-at "[ \t]*\\(?:%.*\\)?$")))
          (let ((bol (progn (goto-char beg) (line-beginning-position)))
                (eol (progn (goto-char end) (line-end-position))))
            (list bol eol
                  (replace-regexp-in-string
                   "^" "% " (buffer-substring-no-properties bol eol)))))))))

(defun latex-unused-macros--comment (defs)
  "Comment out DEFS after confirmation and update the list."
  (let ((skipped 0) operations)
    (dolist (group (seq-group-by #'latex-unused-macros--def-file defs))
      (let ((end 0) edits)
        (with-current-buffer (find-file-noselect (car group))
          (dolist (def (sort (cdr group) :key #'latex-unused-macros--def-beg))
            (let ((edit (latex-unused-macros--edit def)))
              (cond ((null edit) (cl-incf skipped))
                    ((< (car edit) end))  ; within another one
                    (t (push edit edits)
                       (setq end (nth 1 edit)))))))
        (when edits
          (push (refactor-file-edit :file (car group) :edits (nreverse edits))
                operations))))
    (when (and operations
               (let ((refactor-confirmation 'summary))
                 (car (refactor-apply-changeset
                       (nreverse operations) :origin 'latex-unused-macros))))
      (revert-buffer))
    (when (> skipped 0)
      (message "Skipped %d: text changed (g) or other code on the line"
               skipped))))

(defun latex-unused-macros-comment (beg end)
  "Comment out the definition at point, or those between BEG and END."
  (interactive (if (use-region-p)
                   (list (region-beginning) (region-end))
                 (list (point) (point))))
  (latex-unused-macros--comment
   (or (latex-unused-macros--listed beg end)
       (user-error "No definition here"))))

(defun latex-unused-macros-comment-all ()
  "Comment out all listed definitions.
Leave out packages and macros like \\def, which may redefine a macro of
a package."
  (interactive)
  (latex-unused-macros--comment
   (or (cl-remove-if
        (lambda (def)
          (or (string-suffix-p ".sty" (latex-unused-macros--def-file def))
              (member (latex-unused-macros--def-macro def)
                      '("def" "gdef" "edef" "xdef" "DeclareRobustCommand"
                        "DeclareDocumentCommand"))))
        (latex-unused-macros--listed (point-min) (point-max)))
       (user-error "Nothing to comment out"))))

;;;###autoload
(defun latex-unused-macros ()
  "List macros that the current LaTeX document defines but never uses.
See the commentary of the library for the limits."
  (interactive)
  (let ((master (expand-file-name (TeX-master-file t))))
    (with-current-buffer (get-buffer-create "*unused macros*")
      (setq default-directory (file-name-directory master))
      (latex-unused-macros-list-mode)
      (setq latex-unused-macros--master master)
      (latex-unused-macros--list)
      (goto-char (point-min))
      (display-buffer (current-buffer)))))

(provide 'latex-unused-macros)
;;; latex-unused-macros.el ends here
