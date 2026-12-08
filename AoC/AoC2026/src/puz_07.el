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
                     )
                    ((rx bol (let item (+ alpha)) " is between "
                         (let itemb (+ alpha)) " and " (let itemc (+ alpha)) eol)
                     (puthash item (list "between" itemb itemc) items))
                    (_ (message "Bad line: %S" line ))))
      items)))

;;(puz-parse)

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
    (message "%s,%s" (car res) (cadr res))))

(message "Solution for part 1 is = %S" (puz-solve-part1  (puz-parse)))
;; (aoc-submit-answer (puz-solve-part1 (puz-parse)) 1)


;; Problem specific parser
(defun puz-parse2 ()
  "Parse `*puz-scratch*'."
  (with-current-buffer "*puz-scratch*"
    (let* ((puz-string (buffer-string))
           (parsed (split-string puz-string "\n"  t) )
           (items (make-hash-table :test 'equal)))
      (cl-loop for line in parsed
               do (pcase line
                    ((rx bol (let item (+ alpha)) " is at " (let a (+ digit)) "," (let b (+ digit)) eol)
                     (puthash item (append (gethash item items) (list "at" (string-to-number a) (string-to-number  b) )) items))
                    ((rx bol (let item (+ alpha)) " is "
                         (let a (0+ (any "-" "+"))(+ digit)) "," (let b (0+ (any "-" "+"))(+ digit))
                         " from " (let itemb (+ alpha)) eol)
                     (puthash item (append (gethash item items) (list "from" itemb (string-to-number a) (string-to-number b))) items)
                     )
                    ((rx bol (let item (+ alpha)) " is between "
                         (let itemb (+ alpha)) " and " (let itemc (+ alpha)) eol)
                     (puthash item (append (gethash item items) (list "between" itemb itemc)) items))
                    (_ (message "Bad line: %S" line ))))
      items)))


(defun puz-wrap2 ()
  (interactive)
  (puz-solve-part2  (puz-parse2)))

(keymap-set global-map "C-c p 2" #'puz-wrap2 )

(defun puz-solve-part2 (parsed)
  "Solve Part 2 using PARSED."
  (let* ((max-lisp-eval-depth 50000)
         (seen-var (make-hash-table :test 'equal))
         (seen-eq   (make-hash-table :test 'equal))
         (q (list "X"))
         (items parsed)
         (z3forms nil)
         (z3vars nil)
         (rev (lambda (p)
                (cl-loop for k being the hash-key of items using (hash-values v)
                         if (member p v)
                         collect k))))
    (cl-loop while q
             for itm = (pop q)
             do (puthash itm t seen-var)
             if (gethash itm items)
             do (puthash itm t seen-eq)
             and do (cl-loop with newitms =  (cdr (gethash itm items))
                             for newitm in newitms
                             unless (or (numberp newitm) (gethash newitm seen-var) (member newitm (list "at" "between" "from")))
                             do (push newitm q))
             else do (dolist (x (funcall rev itm)) (push x q)))
    ;; Generate z3 forms
    ;; First declare all variables
    (setq z3forms (cl-loop for var in (hash-table-keys seen-var)
                           collect `(declare-const ,(intern (concat var "x")) Int)
                           collect `(declare-const ,(intern (concat var "y")) Int)
                           ))
    (setq z3vars (cl-loop for var in (hash-table-keys seen-var)
                          collect (intern (concat var "x"))
                          collect (intern (concat var "y"))
                          ))
    ;(message "%s" z3vars)
    ;; do a line by line rescan
    (with-current-buffer "*puz-scratch*"
      (cl-loop for line in (split-string (buffer-string) "\n" t)
               do (pcase line
                    ((rx bol (let item (+ alpha)) " is at " (let a (+ digit)) "," (let b (+ digit)) eol)
                     (when (gethash item seen-eq) (setq z3forms (append z3forms (list `(assert (= ,(intern (concat item "x")) ,(string-to-number a)))
                                                                                      `(assert (= ,(intern (concat item "y")) ,(string-to-number b)))
                                                                                      )))))
                    ((rx bol (let item (+ alpha)) " is "
                         (let a (0+ (any "-" "+"))(+ digit)) "," (let b (0+ (any "-" "+"))(+ digit))
                         " from " (let itemb (+ alpha)) eol)
                     (when (gethash item seen-eq) (setq z3forms (append z3forms (list `(assert (= ,(intern (concat item "x")) (+ ,(intern (concat itemb "x")) ,(string-to-number a))))
                                                                                      `(assert (= ,(intern (concat item "y")) (+ ,(intern (concat itemb "y")) ,(string-to-number b)))))))))
                    ((rx bol (let item (+ alpha)) " is between "
                         (let itemb (+ alpha)) " and " (let itemc (+ alpha)) eol)
                     (when (gethash item seen-eq) (setq z3forms (append z3forms (list
                                                                                 `(assert (= ,(intern (concat item "x")) (/ (+ ,(intern (concat itemb "x")) ,(intern (concat itemc "x"))) 2 )))
                                                                                 `(assert (= ,(intern (concat item "y")) (/ (+ ,(intern (concat itemb "y")) ,(intern (concat itemc "y"))) 2 )))
                                                                                 `(assert (= 0 (mod (+ ,(intern (concat itemb "x")) ,(intern (concat itemc "x"))) 2 )))
                                                                                 `(assert (= 0 (mod (+ ,(intern (concat itemb "y")) ,(intern (concat itemc "y"))) 2 )))
                                                                                 ))))
                     )
                    (_ ;; (message "Bad line: %S" line )
                     ))))
    ;(setq z3forms (append z3forms (list `(assert (not (and (= Xx 0) (= Xy 0)))))))
    ;(setq z3forms (append z3forms (list `(assert (not (and (= Xx 111) (= Xy 0)))))))    
    (puz-z3-solve z3forms z3vars)
    ))


;Nvar: 918
;Neq: 609 


;; (defun puz-wrap2 ()
;;   (interactive)
;;   (puz-solve-part2))


;; ;; Simple solution
;; (defun puz-solve-part2 ()
;;   (with-current-buffer "*puz-scratch*"
;;     (let* ((puz-string (buffer-string))
;;            (parsed (split-string puz-string "\n"  t) )
;;            (seen-var (make-hash-table :test 'equal))
;;            (z3forms nil))
;;       (cl-loop for line in parsed
;;                do (pcase line
;;                     ((rx bol (let item (+ alpha)) " is at " (let a (+ digit)) "," (let b (+ digit)) eol)
;;                      (setq z3forms (append z3forms (list `(assert (= ,(intern (concat item "x")) ,(string-to-number a)))
;;                                                          `(assert (= ,(intern (concat item "y")) ,(string-to-number b)))
;;                                                          )))
;;                      (puthash item t seen-var)
;;                      )
;;                     ((rx bol (let item (+ alpha)) " is "
;;                          (let a (0+ (any "-" "+"))(+ digit)) "," (let b (0+ (any "-" "+"))(+ digit))
;;                          " from " (let itemb (+ alpha)) eol)
;;                      (setq z3forms (append z3forms (list `(assert (= ,(intern (concat item "x")) (+ ,(intern (concat itemb "x")) ,(string-to-number a))))
;;                                                          `(assert (= ,(intern (concat item "y")) (+ ,(intern (concat itemb "y")) ,(string-to-number b)))))))
;;                      (puthash item t seen-var)
;;                      (puthash itemb t seen-var)
;;                      )
;;                     ((rx bol (let item (+ alpha)) " is between "
;;                          (let itemb (+ alpha)) " and " (let itemc (+ alpha)) eol)
;;                      (setq z3forms (append z3forms (list `(assert (= ,(intern (concat item "x")) (/ (+ ,(intern (concat itemb "x")) ,(intern (concat itemc "x"))) 2 )))
;;                                                          `(assert (= ,(intern (concat item "y")) (/ (+ ,(intern (concat itemb "y")) ,(intern (concat itemc "y"))) 2 ))))))
;;                      (puthash item t seen-var)
;;                      (puthash itemb t seen-var)
;;                      (puthash itemc t seen-var)
;;                      )
;;                     (_ ;; (message "Bad line: %S" line )
;;                      )))
;;       (setq z3forms (append (cl-loop for var in (hash-table-keys seen-var)
;;                                      collect `(declare-const ,(intern (concat var "x")) Int)
;;                                      collect `(declare-const ,(intern (concat var "y")) Int)
;;                                      ) z3forms))
;;       ;(setq z3forms (append z3forms (list `(assert (not (and (= Xx 0) (= Xy 0)))))))
;;       (puz-z3-solve z3forms '(Xx Xy))
;;       )))


(message "Solution for part 2 is = %S" (puz-solve-part2 (puz-parse)))
;; (aoc-submit-answer (puz-solve-part2 (puz-parse)) 2)


;;; puz_07.el ends here
