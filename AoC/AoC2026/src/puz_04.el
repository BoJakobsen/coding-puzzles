;;; puz_04.el --- AOC 2026 Day 04 -*- lexical-binding: t; -*-

;;; Commentary:
;; Advent of Code puzzle 2026 Day 04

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
(puz-loaders "../data" 04)

;; loads current data into *puz-scratch* buffer.
(puz-load-data) ; 


;; Problem specific parser
(defun puz-parse ()
  "Parse `*puz-scratch*'."
  (with-current-buffer "*puz-scratch*"
    (let ((puz-string (buffer-string))
          )
      (split-string puz-string "\n" t)
         )))

(puz-parse)

;; r o y g b v 

;(string-match-p (rx  "o" (? alpha) "v" (? alpha) (? alpha) (? alpha) "y" ) "ovyvoovyvoovyvo" ))

(rx  "o" (= 1 alpha) "v" (? alpha) (? alpha) (? alpha) "y" )

;(string-match-p "o[[:alpha:]]?v[[:alpha:]]?[[:alpha:]]?[[:alpha:]]?y" "ovyvoovyvoovyvo")



;(string-match-p (string-replace "?" "[[:alpha:]]?"  "o??v???y")  "ovyvoovyvoovyvo")

(defun puz-test-prog (prog barcode)
  (string-match-p (string-replace "?" "[[:alpha:]]\\{1\\}" barcode)
                  (apply #'concat (make-list (1+ (/ (length barcode) (length prog))) prog))))

(puz-test-prog "" "???")
;;ovyvoovyvoovyvo


(defun puz-solve-part1 (parsed)
  "Solve Part 1 using PARSED."
  (let ((minlen)
        (res 0))
    (cl-labels ((find-min (prog cols barcode)
                  (if (puz-test-prog prog barcode)
                      (if (> minlen (length prog))
                          (setq minlen (length prog)))
                    (if (> minlen (1+ (length prog)))
                        (cl-loop for col in cols
                                 for new-prog = (concat prog (list col))
                                 do (find-min new-prog cols barcode))))))
      (cl-loop for bc in parsed
               for cols = (seq-uniq (seq-remove (lambda (c) (eql c ??)) bc))
               if (= 0 (length cols))
               do (setq cols (list ?r))
               do (setq minlen (1+ (length bc)))
               do (find-min "" cols bc )
               do (cl-incf res minlen)
               ;do (message "%s %s" bc minlen)
               ))
    res
    ))

(message "Solution for part 1 is = %S" (puz-solve-part1  (puz-parse)))
(aoc-submit-answer (puz-solve-part1 (puz-parse)) 1)

(defun puz-solve-part2 (parsed)
  "Solve Part 2 using PARSED."
  (let (())
    nil
    ))

(message "Solution for part 2 is = %S" (puz-solve-part2 (puz-parse)))
;; (aoc-submit-answer (puz-solve-part2 (puz-parse)) 2)


;;; puz_04.el ends here
