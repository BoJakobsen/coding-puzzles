;;; puz_05.el --- AOC 2026 Day 05 -*- lexical-binding: t; -*-

;;; Commentary:
;; Advent of Code puzzle 2026 Day 05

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

;; Not really needed, but I thought I needed a more complicated state but that was just a misread, .
(cl-defstruct puz-state
  "Simpel structure for the state."
    (disp "0"))

;; By opcodes are.
;; [1->9] [oct] [*9] [3] [0->9] [bksp] [/2] [*8] [7]
(defun puz--define-op ()
  "Primitively generate op code table. State is kept as a string.
This could be made into some nice macros and parsing the input."
  (let ((op (make-vector 9 nil)))
    (aset op 0    ; [1-9]
          (lambda (state)
            (setf (puz-state-disp state)
                  (string-replace "1" "9" (puz-state-disp state)))))
    (aset op 1    ; [oct]
          (lambda (state)
            (setf (puz-state-disp state)
                  (format "%o" (string-to-number (puz-state-disp state))))))
    (aset op 2  ; [*9]
          (lambda (state)
            (setf (puz-state-disp state)
                  (number-to-string (* 9 (string-to-number (puz-state-disp state)))))))
    (aset op 3  ;[3]
          (lambda (state)
            (setf (puz-state-disp state)
                  (if (equal (puz-state-disp state) "0")
                      "3"
                    (concat (puz-state-disp state) "3")))))
    (aset op 4 ;; [0->9]
          (lambda (state)
            (setf (puz-state-disp state)
                  (string-replace "0" "9" (puz-state-disp state)))))
    (aset op 5 ; [bksp]
          (lambda (state)
            (setf (puz-state-disp state)
                  (if (eq 1 (length (puz-state-disp state)))
                      "0"
                      (seq-subseq (puz-state-disp state) 0 -1)))))
    (aset op 6 ; [/2]
          (lambda (state)
            (setf (puz-state-disp state)
                  (number-to-string (floor (string-to-number (puz-state-disp state)) 2)))))
    (aset op 7 ; [*8]
          (lambda (state)
            (setf (puz-state-disp state)
                  (number-to-string (* (string-to-number (puz-state-disp state)) 8)))))
    (aset op 8 ; [7]
          (lambda (state)
            (setf (puz-state-disp state)
                  (if (equal (puz-state-disp state) "0")
                     "7"
                    (concat (puz-state-disp state) "7")))))
    op))

(defun puz-solve-part1 ()
  "Solve Part 1 using PARSED."
  (let ((s0 (make-puz-state))
        (op (puz--define-op))
        (seen (make-hash-table)))
    (puthash (string-to-number (puz-state-disp s0)) t seen)
    (cl-loop for n1 from 0 to 8
             for s1 = (copy-puz-state s0)
             do (funcall (aref op n1) s1)
             do (puthash (string-to-number (puz-state-disp s1)) t seen)
             do (cl-loop for n2 from 0 to 8
                         for s2 = (copy-puz-state s1)
                         do (funcall (aref op n2) s2)
                         do (puthash (string-to-number (puz-state-disp s2)) t seen)
                         do (cl-loop for n3 from 0 to 8
                                     for s3 = (copy-puz-state s2)
                                     do (funcall (aref op n3) s3)
                                     do (puthash (string-to-number (puz-state-disp s3)) t seen))))
    (apply #'+ (hash-table-keys seen))))

(message "Solution for part 1 is = %S" (puz-solve-part1))
;(aoc-submit-answer (puz-solve-part1) 1)

(defun puz-solve-part2 ()
  "Solve Part 2 using PARSED."
  (let ((s0 (make-puz-state))
        (ops (puz--define-op))
        (seen (make-hash-table)))
    (cl-labels ((loop-it (op state)
                  (funcall (aref ops op) state)
                  (unless (or (gethash (string-to-number (puz-state-disp state)) seen)
                              (< 4 (length (puz-state-disp state))))
                    (puthash (string-to-number (puz-state-disp state)) t seen)
                    (cl-loop for n from 0 to 8
                             do (loop-it n (copy-puz-state state))))))
      (cl-loop for n from 0 to 8
               do (message "%s" n)
               for s1 =  (copy-puz-state s0)
               do (loop-it n s1)))
    (apply #'+ (hash-table-keys seen))))


;; Properly better to set this in a local context
(setq max-lisp-eval-depth 100000)
(message "Solution for part 2 is = %S" (puz-solve-part2))
;(aoc-submit-answer (puz-solve-part2) 2)

;;; puz_05.el ends here
