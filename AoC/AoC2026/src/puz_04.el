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
    (let ((puz-string (buffer-string)))
      (split-string puz-string "\n" t))))

;(puz-parse)

(defun puz-test-prog (prog barcode)
  (string-match-p (string-replace "?" "[[:alpha:]]\\{1\\}" barcode)
                  (apply #'concat (make-list (1+ (/ (length barcode) (length prog))) prog))))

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
               do (cl-incf res minlen)))
    res))

(message "Solution for part 1 is = %S" (puz-solve-part1  (puz-parse)))
;(aoc-submit-answer (puz-solve-part1 (puz-parse)) 1)

;; Much faster
(defun puz-solve-part2 (parsed)
  "Solve Part 2 using PARSED."
  (cl-loop with bc = (apply #'concat  parsed)
           with prog = (make-vector (length bc)  0)
           for n from 1
           do (fillarray prog 0)
           if (cl-loop for k from 0 below (length bc)
                       for nprog = (mod k n)
                       for bck = (aref bc k )
                       if (/=  ?? bck)
                       if (= 0 (aref prog nprog))
                       do (aset prog nprog bck)
                       else if (/= bck (aref prog nprog)) return nil end
                       finally return t)
           return n))

(message "Solution for part 2 is = %S" (puz-solve-part2 (puz-parse)))
;; (aoc-submit-answer (puz-solve-part2 (puz-parse)) 2)


;; Slightly cleaned up and optimized version
(defun puz-solve (parsed)
  "Can solve both parts"
  (cl-loop for bc in parsed
           sum (cl-loop for n from 1
                        for prog = (make-vector n  0)
                        if (cl-loop for k from 0 below (length bc) ;
                                    for nprog = (mod k n) ; prog pos to compare to
                                    for bc-ch = (aref bc k ); barcode char
                                    if (/=  ?? bc-ch) ; always ok 
                                      if (= 0 (aref prog nprog)) ; free slot 
                                        do (aset prog nprog bc-ch) ; set to current ch
                                      else if (/= bc-ch (aref prog nprog)) return nil end ; conflict exis early.
                                    finally return t) ; this only happens if full bc is covered
                        return n))) ; return first time (smallest n)

(message "Solution for part 1 is = %S" (puz-solve (puz-parse)))
(message "Solution for part 2 is = %S" (puz-solve (list (apply #'concat (puz-parse)))))

;;; puz_04.el ends here
