;;; puz_08.el --- AOC 2026 Day 08 -*- lexical-binding: t; -*-

;;; Commentary:
;; Advent of Code puzzle 2026 Day 08

;;; Code:

;; Reset all AOC (puz- name-space) and unload aoc-functions
;;(puz-reset)

;; add the AOC local helper functions
(add-to-list 'load-path
             (expand-file-name "../../../helper_functions"
                               (file-name-directory
                                (or load-file-name buffer-file-name))))
(require 'aoc-functions) ; REMEMBER this does not reload changes from the file
(require 'puz-helpers) ; REMEMBER this does not reload changes from the file

(require 'cl-lib)

;; (Macro) define (puz-load-data) (C-c p d) and
;;                (puz-load-testdata) (C-c p t)
(puz-loaders "../data" 08)

;; loads current data into *puz-scratch* buffer.
(puz-load-data) ; 

;; Problem specific parser
(defun puz-parse ()
  "Parse `*puz-scratch*'."
  (with-current-buffer "*puz-scratch*"
    (let ((puz-string (buffer-string))
          )
      (mapcar (lambda (c) (split-string c ": " t) )(split-string puz-string "\n" t  ))
         )))

;;(puz-parse)

(defun puz-wrap1 ()
    (interactive)  
    (puz-solve-part1  (puz-parse)))
(keymap-set global-map "C-c p 1" #'puz-wrap1 )

(defun puz-grap (n str)
  (vconcat str  (reverse (seq-subseq str (1- n) (+ n n -1 )))))

(defun puz-solve-part1 (parsed)
  "Solve Part 1 using PARSED."
  (let* ((seed (cadr (car parsed)))
        (pstart (string-to-number (cadr (cadr parsed))) )
        (plength (org-babel--string-to-number(cadr (caddr parsed))) )
        (str seed))
    (cl-loop for n from 1
             when (<= (+ plength pstart) (length str ))
             return str
             do (setq str (puz-grap n str)))
    (concat (seq-subseq str (1- pstart) (+ pstart plength -1)  ) )))

(message "Solution for part 1 is = %S" (puz-solve-part1  (puz-parse)))
(aoc-submit-answer (puz-solve-part1 (puz-parse)) 1)

(defun puz-solve-part2 (parsed)
  "Solve Part 2 using PARSED."
  (let (())
    nil
    ))

(message "Solution for part 2 is = %S" (puz-solve-part2 (puz-parse)))
;; (aoc-submit-answer (puz-solve-part2 (puz-parse)) 2)


;;; puz_08.el ends here
