;;; puz_09.el --- AOC 2022 Day 09 -*- lexical-binding: t; -*-

;;; Commentary:
;; Advent of Code puzzle 2022 Day 09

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
(puz-loaders "../data" 09)

;; loads current data into *puz-scratch* buffer.
(puz-load-data) ; 

;; For grid problem
; (puz-grid-init); sets puz-grid-n-cols, puz-grid-n-rows, puz-grid-offsets (8- nab)

;; Problem specific parser
(defun puz-parse ()
  "Parse `*puz-scratch*'."
  (with-current-buffer "*puz-scratch*"
    (let* ((puz-string (buffer-string)))
      (mapcar (lambda (c) (split-string c " " t))  (split-string puz-string "\n" t  )))))

;; (puz-parse)

(defun puz-move-hor (head tail n dir seen)
  (cl-loop for k from 1 to n
           do (cl-incf (car head) dir)
           do (puz-move-tail head tail)
           do (puthash (cons (car tail) (cdr tail)) t seen)))

(defun puz-move-ver (head tail n dir seen)
  (cl-loop for k from 1 to n
           do (cl-incf (cdr head) dir)
           do (puz-move-tail head tail)
           do (puthash (cons (car tail) (cdr tail)) t seen)))

(defun puz-move-tail (head tail)
  (if (or (= (car head) (car tail)) (= (cdr head) (cdr tail))) ; same line
      (when (= 2 (+ (abs (- (car head) (car tail))) (abs (- (cdr head) (cdr tail)))))
        (cl-incf (car tail) (/ (- (car head) (car tail)) 2))
        (cl-incf (cdr tail) (/ (- (cdr head) (cdr tail)) 2))
        )
    (when (= 3 (+ (abs (- (car head) (car tail))) (abs (- (cdr head) (cdr tail)))))
      (if  (= 1 (abs (- (car head) (car tail))))
          (progn (cl-incf (car tail) (- (car head) (car tail)))
                 (cl-incf (cdr tail) (/ (- (cdr head) (cdr tail)) 2)))
        (progn (cl-incf (cdr tail) (- (cdr head) (cdr tail)))
               (cl-incf (car tail) (/ (- (car head) (car tail)) 2))))))
  tail)

(puz-move-tail  (cons -1 0) (cons 1 1)  )

(defun puz-solve-part1 (parsed)
  "Solve Part 1 using PARSED."
  (let* ((head (cons 0 0)) ;x y
        (tail (cons 0 0))
        (seen (make-hash-table :test 'equal)))
    (puthash (cons (car tail) (cdr tail)) t seen)
    (cl-loop for (d  nstr) in parsed
             for n = (string-to-number nstr)
             do (pcase d
                  ("D"
                   (puz-move-ver head tail n -1 seen))
                  ("U"
                   (puz-move-ver head tail n 1 seen))
                  ("L"
                   (puz-move-hor head tail n -1 seen))
                  ("R"
                   (puz-move-hor head tail n 1 seen))))
    (hash-table-count seen)))

(message "Solution for part 1 is = %S" (puz-solve-part1  (puz-parse)))
(aoc-submit-answer (puz-solve-part1 (puz-parse)) 1)

(defun puz-solve-part2 (parsed)
  "Solve Part 2 using PARSED."
  (let (())
    nil
    ))

(message "Solution for part 2 is = %S" (puz-solve-part2 (puz-parse)))
;; (aoc-submit-answer (puz-solve-part2 (puz-parse)) 2)


;;; puz_09.el ends here
