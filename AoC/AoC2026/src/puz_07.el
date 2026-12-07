;;; puz_07.el --- AOC 2026 Day 07 -*- lexical-binding: t; -*-

;;; Commentary:
;; Advent of Code puzzle 2026 Day 07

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
(puz-loaders "../data" 07)

;; loads current data into *puz-scratch* buffer.
(puz-load-data) ; 


;; Problem specific parser
(defun puz-parse ()
  "Parse `*puz-scratch*'."
  (with-current-buffer "*puz-scratch*"
    (let* ((puz-string (buffer-string))
          (parsed (split-string puz-string "\n"  t) )
          (items (make-hash-table :test 'equal)))
      (cl-loop for line in parsed
             do (pcase line
                  ((rx bol (let item (+ alpha)) " is at " (let a (+ digit)) "," (let b (+ digit)) eol)
                   (puthash item (list "at" (string-to-number a) (string-to-number  b) ) items))
                  ((rx bol (let item (+ alpha)) " is "
                       (let a (0+ (any "-" "+"))(+ digit)) "," (let b (0+ (any "-" "+"))(+ digit))
                       " from " (let itemb (+ alpha)) eol)
                   (puthash item (list "from" itemb (string-to-number a) (string-to-number b) ) items)
                   ;(puthash itemb (list "from" item (- (string-to-number a)) (- (string-to-number b)) ) items)
                   )
                  ((rx bol (let item (+ alpha)) " is between "
                       (let itemb (+ alpha)) " and " (let itemc (+ alpha)) eol)
                   (puthash item (list "between" itemb itemc) items))             
                  (_ (message "Bad line: %S" line ))))
         items)))

;(puz-parse)

;; (defun puz-wrap1 ()
;;     (interactive)  
;;     (puz-solve-part1  (puz-parse)))
;; (keymap-set global-map "C-c p 1" #'puz-wrap1 )


(defun puz-solve-part1 (parsed)
  "Solve Part 1 using PARSED."
  (let* ((items parsed)
         (res (cl-labels ((find-pos (item)
                            (if (equal "at" (car (gethash item items)))
                                (cdr (gethash item items))
                              (pcase (car (gethash item items))
                                ("from"
                                 (let* ((info (cdr (gethash item items)))
                                        (p1 (find-pos (car info)))
                                        (p2 (cdr info)))
                                   (list (+ (car p1) (car p2)) (+ (cadr p1) (cadr p2)))))
                                ("between"
                                 (let* ((info (cdr (gethash item items)))
                                        (p1 (find-pos (car info)))
                                        (p2 (find-pos (cadr info))))
                                   (list (/ (+ (car p1) (car p2)) 2)
                                         (/ (+ (cadr p1) (cadr p2)) 2))))))))
                (find-pos "SHOVEL"))))
    (message "%s,%s" (car res) (cadr res)))))

(message "Solution for part 1 is = %S" (puz-solve-part1  (puz-parse)))
;; (aoc-submit-answer (puz-solve-part1 (puz-parse)) 1)

(defun puz-wrap2 ()
    (interactive)  
    (puz-solve-part2  (puz-parse)))
(keymap-set global-map "C-c p 2" #'puz-wrap2 )


(defun puz-solve-part2 (parsed)
  "Solve Part 2 using PARSED."
  (let ((max-lisp-eval-depth 10000)
        (items (make-hash-table :test 'equal))
        (seen (make-hash-table :test 'equal))
        (items parsed))
          ; make parse failures loud
    (let  ((res (cl-labels ((find-pos (item)
                              (unless (gethash item items)
                                (message "Something funny: %s" item))
                                (if (equal "at" (car (gethash item items)))
                                    (cdr (gethash item items))
                                  (pcase (car (gethash item items))
                                    ("from"
                                     (let* ((info (cdr (gethash item items)))
                                            (p1 (find-pos (car info)))
                                            (p2 (cdr info)))
                                       (list (+ (car p1) (car p2)) (+ (cadr p1) (cadr p2)))))
                                    ("between"
                                     (let* ((info (cdr (gethash item items)))
                                            (p1 (find-pos (car info)))
                                            (p2 (find-pos (cadr info)))
                                            )
                                       (list (/ (+ (car p1) (car p2)) 2)
                                             (/ (+ (cadr p1) (cadr p2)) 2))))))))
                    (find-pos "X"))))
      ;(message "%s,%s" (car res) (cadr res))
      )))

KPW


; (message "Solution for part 2 is = %S" (puz-solve-part2 (puz-parse)))
;; (aoc-submit-answer (puz-solve-part2 (puz-parse)) 2)


;;; puz_07.el ends here
