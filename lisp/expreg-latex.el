;;; expreg-latex.el --- LaTeX regions for expreg  -*- lexical-binding: t -*-

;; SPDX-License-Identifier: GPL-3.0-or-later

;;; Commentary:

;; expreg knows no LaTeX.  Its paragraph expander (and the optional
;; sentence one) cuts environments in half, since AUCTeX treats \begin
;; lines as paragraph starts but \end lines as separators, and its
;; bracket regions see only ( and ), not the \left/\right in front.
;;
;; `expreg-latex-setup', run from `LaTeX-mode-hook', adds regions for
;; macros with all their arguments (\cite[Thm.~3]{book}), tied words
;; (Lemma~\ref{...}), delimiter pairs (\left(...\right),
;; \bigl[...\bigr], ...), environments and math ($...$, \[...\], ...),
;; each inside and whole, and sentences and paragraphs that do not cut
;; through environments.  It drops expreg's paragraph expander and its
;; bracket regions that cut through a \left...\right pair.
;;
;; Requires AUCTeX.

;;; Code:

(require 'expreg)
(require 'latex)
(require 'texmathp)
(require 'cl-lib)
(require 'seq)

(defconst expreg-latex--delim-open "\\\\\\(?:left\\|[Bb]igg?l\\)\\b")
(defconst expreg-latex--delim-close "\\\\\\(?:right\\|[Bb]igg?r\\)\\b")

(defun expreg-latex--balanced-p (beg end)
  "Non-nil if BEG..END cuts through no environment and no \\left...\\right."
  (and (= (how-many "\\\\begin\\b" beg end) (how-many "\\\\end\\b" beg end))
       (= (how-many expreg-latex--delim-open beg end)
          (how-many expreg-latex--delim-close beg end))))

(defun expreg-latex--delim-scan (from dir)
  "Find the unmatched \\left-like (DIR -1) or \\right-like (DIR 1) from FROM.
Return (MACRO-START DELIM-START . DELIM-END), or nil."
  (save-excursion
    (goto-char from)
    (let ((re (concat expreg-latex--delim-open "\\|" expreg-latex--delim-close))
          (depth 0) found)
      (while (and (not found) (re-search-forward re nil t dir))
        (if (eq (< dir 0) (save-excursion (goto-char (match-beginning 0))
                                          (looking-at expreg-latex--delim-open)))
            (if (= depth 0) (setq found (match-beginning 0)) (setq depth (1- depth)))
          (setq depth (1+ depth))))
      (when found
        (goto-char found)
        (looking-at re)
        (goto-char (match-end 0))
        (skip-chars-forward " \t")
        (looking-at "\\\\[a-zA-Z]+\\|\\\\.\\|.") ; (, \{, \langle, ., ...
        (cons found (cons (match-beginning 0) (match-end 0)))))))

(defun expreg-latex--regions ()
  "Expreg regions for LaTeX: macros, delimiters, environments, math,
sentences, paragraphs."
  (let ((pos (point)) regions insides b)
    ;; Enclosing macros with all their arguments, plus `Lemma~\ref{...}'
    (save-excursion
      (while (and (setq b (TeX-find-macro-boundaries)) (<= (car b) pos))
        (when (expreg-latex--balanced-p (car b) (cdr b))
          (push `(LaTeX-macro . ,b) regions))
        (goto-char (car b))
        (when (eq (char-before) ?~)
          (skip-chars-backward "^ \t\n")
          (push `(LaTeX-tied ,(point) . ,(cdr b)) regions))
        (if (bobp) (setq b nil) (backward-char))))
    ;; Enclosing \left...\right, \bigl...\bigr, ...: inside and whole
    (let ((b pos) (e pos) o c)
      (while (and (setq o (expreg-latex--delim-scan b -1))
                  (setq c (expreg-latex--delim-scan e 1)))
        (push `(LaTeX-delims-inside
                ,(save-excursion (goto-char (cddr o))
                                 (skip-chars-forward " \t\n") (point))
                . ,(save-excursion (goto-char (car c))
                                   (skip-chars-backward " \t\n") (point)))
              regions)
        (push `(LaTeX-delims ,(car o) . ,(cddr c)) regions)
        (setq b (car o) e (cddr c))))
    ;; Enclosing environments: whole, and inside (without the \begin and
    ;; \end lines and a \label right after \begin)
    (save-excursion
      (while (and (not (bobp)) (ignore-errors (LaTeX-find-matching-begin) t))
        (let* ((beg (point))
               (head-end (cdr (TeX-find-macro-boundaries))) ; \begin{env}[..]{..}
               (end (save-excursion (goto-char head-end)
                                    (LaTeX-find-matching-end) (point)))
               (in-beg (save-excursion
                         (goto-char head-end)
                         (skip-chars-forward " \t\n")
                         (when (looking-at "\\\\label{[^}]*}")
                           (goto-char (match-end 0))
                           (skip-chars-forward " \t\n"))
                         (point)))
               (in-end (save-excursion (goto-char end) (search-backward TeX-esc)
                                       (skip-chars-backward " \t\n") (point))))
          (push `(LaTeX-env ,beg . ,end) regions)
          (when (< in-beg in-end)
            (push `(LaTeX-env-inside ,in-beg . ,in-end) regions))
          (setq insides (nconc insides (list (cons in-beg in-end))))
          (goto-char beg)
          (unless (bobp) (backward-char)))))
    ;; Innermost $...$, $$...$$, \(...\), \[...\]: inside and whole
    ;; (math environments are covered above)
    (save-excursion
      (when-let* (((texmathp))
                  (open (car texmathp-why))
                  (close (cdr (assoc open '(("$" . "$") ("$$" . "$$")
                                            ("\\(" . "\\)") ("\\[" . "\\]")))))
                  (beg (cdr texmathp-why))
                  (in-beg (+ beg (length open)))
                  ((progn (goto-char in-beg) (search-forward close nil t))))
        (push `(LaTeX-math ,beg . ,(point)) regions)
        (goto-char (match-beginning 0))
        (skip-chars-backward " \t\n")
        (let ((in-end (point)))
          (goto-char in-beg)
          (skip-chars-forward " \t\n")
          (when (< (point) in-end)
            (push `(LaTeX-math-inside ,(point) . ,in-end) regions)))))
    ;; Sentence and paragraph.  AUCTeX's paragraphs (hence sentences)
    ;; stop at \begin and \end lines, so move with blank-line paragraphs,
    ;; clip to the innermost environment not wholly inside the region
    ;; (point in a displayed equation gets the sentence around it), and
    ;; drop regions that would cut through an environment.
    (let ((paragraph-start "\f\\|[ \t]*$") (paragraph-separate "[ \t\f]*$"))
      (dolist (move '((LaTeX-sentence forward-sentence . backward-sentence)
                      (LaTeX-paragraph forward-paragraph . backward-paragraph)))
        (save-excursion
          (goto-char pos)
          (funcall (cadr move))
          (skip-chars-backward " \t\n")
          (let* ((end (point))
                 (beg (progn (funcall (cddr move)) (skip-chars-forward " \t\n")
                             (point)))
                 (in (or (seq-find (lambda (i) (or (< (car i) beg) (> (cdr i) end)))
                                   insides)
                         (cons (point-min) (point-max))))
                 (beg (max beg (car in)))
                 (end (min end (cdr in))))
            (when (and (< beg end) (expreg-latex--balanced-p beg end))
              (push `(,(car move) ,beg . ,end) regions))))))
    regions))

;; Filter over expreg's output: its bracket regions see only ( and ),
;; not the \left/\right in front of them.  Needed as long as expreg has
;; no hook for LaTeX-aware brackets.
(defun expreg-latex--list ()
  "`expreg--list' without regions that cut through \\left...\\right."
  (seq-filter (lambda (r) (expreg-latex--balanced-p (cadr r) (cddr r)))
              (expreg--list)))

;;;###autoload
(defun expreg-latex-setup ()
  "Use LaTeX regions for expreg in the current buffer."
  (setq-local expreg-functions
              (cons #'expreg-latex--regions
                    (cl-substitute #'expreg-latex--list #'expreg--list
                                   (remq #'expreg--paragraph-defun
                                         expreg-functions)))))

(provide 'expreg-latex)
;;; expreg-latex.el ends here
