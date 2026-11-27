;;; puz_08.el --- AOC 2022 Day 08 -*- lexical-binding: t; -*-

;;; Commentary:
;; Advent of Code puzzle 2022 Day 08

;;; Code:

;; Reset all AOC (puz- name-space) and unload aoc-functions
;;(puz-reset)

;; add the AOC local helper functions
(add-to-list 'load-path
             (expand-file-name "../../helper_functions"
                               (file-name-directory
                                (or load-file-name buffer-file-name))))
(require 'aoc-functions) ; REMEMBER this does not reload changes from the file
(require 'cl-lib)

;; (Macro) define (puz-load-data) (C-c p d) and
;;                (puz-load-testdata) (C-c p t)
(puz-loaders "../data" 08)

;; loads current data into *puz-scratch* buffer.
(puz-load-data) ; 

;; For grid problem
; (puz-grid-init); sets puz-grid-n-cols, puz-grid-n-rows, puz-grid-offsets (8- nab)

;; Problem specific parser
(defun puz-parse ()
  "Parse `*puz-scratch*'.
Returns list of list of numbers."
  (with-current-buffer "*puz-scratch*"
    (let ((puz-string (buffer-string))
          (parsed nil))
      (puz-mapcar2 #'string-to-number  (mapcar (lambda (line) (split-string line "" t)) (split-string puz-string "\n" t))))))

;;(puz-parse)

(defun puz-solve-part1 (parsed)
  "Solve Part 1 using PARSED."
  (let* ((num-visible 0)
         (count-it (lambda (line) ;; let over lambda style function.
                     (cl-loop with maxheight = -1
                              for height in-ref line
                              for height-num = (if (consp height) (car height) height)
                              if (> height-num maxheight)
                              do (progn
                                   (setq maxheight height-num)
                                   (if  (not (consp height))
                                       (progn
                                         (setf height (cons height-num t))
                                         (cl-incf num-visible)))) ;; inc count.
                              finally return line))))
    (cl-loop for line in-ref parsed ;; loop over rows
             do (progn
                  (setf line (funcall count-it line))
                  (setf line (reverse (funcall count-it (reverse line))))))
    (cl-loop for line in-ref (apply #'cl-mapcar #'list parsed) ;; swap row and columns.
             do (progn
                  (setf line (funcall count-it line))
                  (setf line (reverse (funcall count-it (reverse line))))))
    num-visible))


(message "Solution for part 1 is = %S" (puz-solve-part1  (puz-parse)))
;;(aoc-submit-answer (puz-solve-part1 (puz-parse)) 1)

(defun puz-last (list)
  (car (last list))
  )

(defun puz-solve-part2 (parsed)
  "Solve Part 2 using PARSED."
  (let* ((trees (puz-mapcar2 #'list parsed))
        (mark-it (lambda (line)
                   (cl-loop for height in-ref line
                            for cnt from 0
                            do (if (setq pos (seq-position (mapcar #'puz-last (reverse (seq-take line cnt))) (puz-last height) #'>= ))
                                (push (+ 1 pos) height)
                                (push cnt height))
                            finally return line
                            ))))
    ;; (cl-loop for line in-ref trees ;; loop over rows
    ;;          do (progn
    ;;               (setf line (funcall mark-it line))
    ;;               (setf line (reverse (funcall mark-it (reverse line))))))
    (cl-loop for line in-ref (apply #'cl-mapcar #'list trees) ;; swap row and columns.
             do (progn
                  (setf line (funcall mark-it line))
                  (setf line (reverse (funcall mark-it (reverse line))))))
    trees
    ))
(puz-solve-part2 (puz-parse))



(message "Solution for part 2 is = %S" (puz-solve-part2 (puz-parse)))
;; (aoc-submit-answer (puz-solve-part2 (puz-parse)) 2)


;;; puz_08.el ends here
