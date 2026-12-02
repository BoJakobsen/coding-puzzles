;;; puz_02.el --- AOC 2026 Day 02 -*- lexical-binding: t; -*-

;;; Commentary:
;; Advent of Code puzzle 2026 Day 02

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
(puz-loaders "../data" 02)

;; loads current data into *puz-scratch* buffer.
(puz-load-data) ; 

;; Problem specific parser
(defun puz-parse ()
  "Parse `*puz-scratch*'."
  (with-current-buffer "*puz-scratch*"
    (let ((puz-string (buffer-string)))
      (mapcar #'string-to-char (split-string (car (split-string puz-string "\n" t)) "" t)))))

(defun puz-distance (a b dat)
  (let* ((start-pos (cl-position a dat ))
         (end-pos (cl-position b dat :start (1+ start-pos))))
    (- end-pos  start-pos)))

(defun puz-solve-part1 (parsed)
  "Solve Part 1 using PARSED."
  (let ((waypoints (mapcar #'string-to-char (split-string "roygbvroygbv" "" t))))
    (cl-loop for start-pos in (append (list ?r) parsed)
             for end-pos in parsed
             sum (puz-distance start-pos end-pos waypoints))))

(message "Solution for part 1 is = %S" (puz-solve-part1  (puz-parse)))
;(aoc-submit-answer (puz-solve-part1 (puz-parse)) 1)

(defun puz-max-distance (a bs dat)
  (let* ((start-pos (cl-position a dat))
         (maxdist (cl-loop for b in bs
                           maximize (- (cl-position b dat :start (1+ start-pos)) start-pos))))
    (cl-loop for b in bs
             until (= maxdist (- (cl-position b dat :start (1+ start-pos)) start-pos)) 
             finally return (cons b maxdist))))
    
(defun puz-solve-part2 (parsed)
  "Solve Part 2 using PARSED."
  (let ((cur-way ?r)
        (waypoints (mapcar #'string-to-char (split-string "roygbvroygbv" "" t)))
        (avail (list ?r ?o ?y ?g ?b ?v))
        (res 0))
    (cl-loop while avail
             for (a . b) = (puz-max-distance cur-way avail waypoints)
             if (seq-contains-p parsed a)
             do (progn
                  (cl-incf res b)
                  (cl-incf res (* 6 (1- (seq-count (lambda (c) (= c a)) parsed))))
                  (setq cur-way a))
             do (setq avail (delq a avail)))
    res))

(message "Solution for part 2 is = %S" (puz-solve-part2 (puz-parse)))
;(aoc-submit-answer (puz-solve-part2 (puz-parse)) 2)


;;; puz_02.el ends here
