;;; puz_11.el --- AOC 2026 Day 11 -*- lexical-binding: t; -*-

;;; Commentary:
;; Advent of Code puzzle 2026 Day 11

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
(puz-loaders "../data" 11)

;; loads current data into *puz-scratch* buffer.
(puz-load-data) ; 

;; Problem specific parser
(defun puz-parse ()
  "Parse `*puz-scratch*'."
  (with-current-buffer "*puz-scratch*"
    (let ((puz-string (buffer-string))
          )
      (split-string puz-string "\n" t )
         )))

;(puz-parse)  

(defun puz-solve-part1 (parsed)
  "Solve Part 1 using PARSED."
  (let ((ACC 2026))
    (cl-loop for line in parsed
             do (pcase line
                  ((rx bol "acc = acc + " (let a (0+ (any "-" "+"))(+ digit)) " if acc " (let g (any "<" ">")) " " (let b (0+ (any "-" "+"))(+ digit))  eol)
                   (when (funcall (intern-soft g) ACC (string-to-number b))
                     (setq ACC (+ ACC (string-to-number a)))))
                  ((rx bol "acc = acc + " (let a (0+ (any "-" "+"))(+ digit)) eol)
                   (setq ACC (+ ACC (string-to-number a))))
                  ((rx bol "acc = " (let a (0+ (any "-" "+"))(+ digit)) " - acc" " if acc " (let g (any "<" ">")) " " (let b (0+ (any "-" "+"))(+ digit))  eol)
                   (when (funcall (intern-soft g) ACC (string-to-number b))
                     (setq ACC (- (string-to-number a) ACC ))))
                  ((rx bol "acc = " (let a (0+ (any "-" "+"))(+ digit)) " - acc"  eol)
                   (setq ACC (- (string-to-number a) ACC )))
                  (_ (error "unknow %s" line ))))
    ACC))

;; (defun puz-wrap1 ()
;;     (interactive)
;;     (puz-solve-part1  (puz-parse)))
;; (keymap-set global-map "C-c p 1" #'puz-wrap1 )

(message "Solution for part 1 is = %S" (puz-solve-part1  (puz-parse)))
;(aoc-submit-answer (puz-solve-part1 (puz-parse)) 1)

(defun puz-solve-part2 (parsed)
  "Solve Part 2 using PARSED."
  (let ((ACC 2026))
    (cl-loop for line in parsed
             do (pcase line
                  ((rx bol "acc = acc + " (let a (0+ (any "-" "+"))(+ digit)) " if acc " (let g (any "<" ">")) " " (let b (0+ (any "-" "+"))(+ digit))  eol)
                   (message "1: %s %s %s %s" ACC a b g  )
                   (when (funcall (intern-soft g) ACC (string-to-number b))
                         (setq ACC (+ ACC (string-to-number a))))
                   (message "%s" ACC)
                   )
                  ((rx bol "acc = acc + " (let a (0+ (any "-" "+"))(+ digit)) eol)
                   (message "2: %s %s" ACC a  )
                   (setq ACC (+ ACC (string-to-number a)))   
                   (message "%s" ACC)
                   )
                  ((rx bol "acc = " (let a (0+ (any "-" "+"))(+ digit)) " - acc" " if acc " (let g (any "<" ">")) " " (let b (0+ (any "-" "+"))(+ digit))  eol)
                   (message "3: %s %s %s %s" ACC a b g  )
                   (when (funcall (intern-soft g) ACC (string-to-number b))
                         (setq ACC (- (string-to-number a) ACC )))
                   (message "%s" ACC)
                   )
                  ((rx bol "acc = " (let a (0+ (any "-" "+"))(+ digit)) " - acc"  eol)
                   (message "4: %s %s" ACC a  )
                   (setq ACC (- (string-to-number a) ACC ))   
                   (message "%s" ACC)
                   )
                  (_ (error "unknow %s" line ))
                  ))
    (message "%s" ACC)   
    ))


(defun puz-wrap2 ()
    (interactive)
    (puz-solve-part2  (puz-parse)))
(keymap-set global-map "C-c p 1" #'puz-wrap1 )


(message "Solution for part 2 is = %S" (puz-solve-part2 (puz-parse)))
;; (aoc-submit-answer (puz-solve-part2 (puz-parse)) 2)


;;; puz_11.el ends here
