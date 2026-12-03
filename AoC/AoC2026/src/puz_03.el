;;; puz_03.el --- AOC 2026 Day 03 -*- lexical-binding: t; -*-

;;; Commentary:
;; Advent of Code puzzle 2026 Day 03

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
(puz-loaders "../data" 03)

;; loads current data into *puz-scratch* buffer.
; (puz-load-data) 

;; For puzzle work a few special vars are ok
(defvar puz-grid-n-cols nil "Width of the current puzzle grid (chars)." )
(defvar puz-grid-n-rows nil "Height of the current puzzle grid (lines)." )
(defvar puz-grid-offsets nil "Precomputed 8-neighbor buffer offsets." )
(defvar puz-grid-stride nil "Precomputed stride." )

(defun puz-solve-part1 ()
  "Solve Part 1."
  (let ((vgrid (puz-grid-to-vec-init ?.)))
    (cl-loop for r from 0 to puz-grid-n-rows
             sum (cl-loop for c from 0 to puz-grid-n-cols
                          if (= ?# (puz-grid-vector-get vgrid c r))
                          sum (cl-loop for offset from 1 to
                                       (min (- puz-grid-n-cols c) (- puz-grid-n-rows r))
                                       count (and (= ?# (puz-grid-vector-get vgrid (+ c offset) r))
                                                  (= ?# (puz-grid-vector-get vgrid c (+ r offset )))
                                                  (= ?# (puz-grid-vector-get vgrid (+ c offset ) (+ r offset)))))))))

(message "Solution for part 1 is = %S" (puz-solve-part1))
;;(aoc-submit-answer (puz-solve-part1 ) 1)

;; Not very optimized version,
;; Limiting the `length' and using early exit `and' helps somewhat.
(defun puz-solve-part2 ()
  "Solve Part 2."
  (let ((vgrid (puz-grid-to-vec-init ?.)))
    (cl-loop for r from 0 to puz-grid-n-rows
             do (message "%s" r )
             sum (cl-loop for c from 0 to puz-grid-n-cols
                          if (eql ?# (puz-grid-vector-get vgrid c r))
                          sum (cl-loop for length from 1 to (max (- puz-grid-n-cols c) (- puz-grid-n-rows r))
                                       sum (cl-loop for d1 from 0 to (1- length)
                                                    for d2 = (- length d1) 
                                                    count (and (eql ?# (puz-grid-vector-get vgrid (+ c d1) (+ r d2)))
                                                               (eql ?# (puz-grid-vector-get vgrid (+ c d1 (- d2)) (+ r d1 d2 )))
                                                               (eql ?# (puz-grid-vector-get vgrid (- c d2) (+ r d1))))))))))

(message "Solution for part 2 is = %S" (puz-solve-part2))
;;(aoc-submit-answer (puz-solve-part2 ) 2)


;;; puz_03.el ends here
