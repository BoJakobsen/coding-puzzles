;;; puz_01.el --- AOC 2026 Day 01 -*- lexical-binding: t; -*-

;;; Commentary:
;; Advent of Code puzzle 2026 Day 01

;;; Code:

;; add the AOC local helper functions
(add-to-list 'load-path
             (expand-file-name "../../../helper_functions"
                               (file-name-directory
                                (or load-file-name buffer-file-name))))
(require 'aoc-functions) ; 
(require 'puz-helpers) ; 

(require 'cl-lib)

;; (Macro) define (puz-load-data) (C-c p d) and
;;                (puz-load-testdata) (C-c p t)
(puz-loaders "../data" 01)

;; loads current data into *puz-scratch* buffer.
(puz-load-data) ; 

;; Problem specific parser
(defun puz-parse ()
  "Parse `*puz-scratch*'."
  (with-current-buffer "*puz-scratch*"
    (let ((puz-string (buffer-string)))
      (mapcar #'string-to-number  (split-string puz-string "\n" t )))))

;; Part 1
(defun puz-solve-part1 (parsed)
  "Solve Part 1 using PARSED."
  (let ((counted (make-vector (1+ (seq-max parsed)) 0)))
    (mapcar (lambda (n) (cl-incf (aref counted n))) parsed )
    (seq-reduce #'* (seq-subseq
                     (flatten-tree (mapcar (lambda (n) (seq-positions counted n))
                                           (seq-uniq (seq-subseq (sort counted :reverse t) 0 3))))
                     0 3) 1)))

(message "Solution for part 1 is = %S" (puz-solve-part1  (puz-parse)))
;(aoc-submit-answer (puz-solve-part1 (puz-parse)) 1)

;; Part 2
(defun puz-solve-part2 (parsed)
  "Solve Part 2 using PARSED."
  (let ((counted (make-vector (1+ (seq-max parsed)) 0))
        (nmost 0))
    (mapcar (lambda (n) (cl-incf (aref counted n))) parsed )
    (seq-reduce #'* (seq-subseq
                     (flatten-tree (mapcar (lambda (n) (seq-positions counted n))
                                           (seq-uniq (seq-subseq (seq-filter #'cl-plusp (sort counted)) 0 3))))
                     0 3) 1)))

(message "Solution for part 2 is = %S" (puz-solve-part2 (puz-parse)))
;(aoc-submit-answer (puz-solve-part2 (puz-parse)) 2)


;;; puz_01.el ends here
