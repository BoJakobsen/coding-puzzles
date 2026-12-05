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

;; (Macro) define (puz-load-data) (C-c p d) and
;;                (puz-load-testdata) (C-c p t)
(puz-loaders "../data" 05)

;; loads current data into *puz-scratch* buffer.
(puz-load-data) ; 

;; For initial solution lets just not do a parser
;; Problem specific parser
;; (defun puz-parse ()
;;   "Parse `*puz-scratch*'."
;;   (with-current-buffer "*puz-scratch*"
;;     (let ((puz-string (buffer-string))
;;           (parsed nil))
;;       nil
;;          )))

;;(puz-parse)  

(cl-defstruct puz-state
  "."
  (octal nil)  (disp "0"))

;; [1->9] [oct] [*9] [3] [0->9] [bksp] [/2] [*8] [7]

(defun puz--define-op ()
  "Primitively generate op code table. State is kept as a string"
  (let ((op (make-vector 9 nil)))
    (aset op 0    ; [1-9]
          (lambda (state)
            (setf (puz-state-disp state)
                  (string-replace "1" "9" (puz-state-disp state)))))
    (aset op 1    ; [oct]
          (lambda (state)
            (setf (puz-state-disp state)
                  (if (puz-state-octal state)
                      (number-to-string (string-to-number (puz-state-disp state) 8 ))
                    (format "%o" (string-to-number (puz-state-disp state)))))
            (setf (puz-state-octal state) (not (puz-state-octal state)))))
    (aset op 2  ; [*9]
          (lambda (state)
            (setf (puz-state-disp state)
                  (number-to-string (* 9 (string-to-number (puz-state-disp state))))
                  )))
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
                      (seq-subseq (puz-state-disp state) 0 -1)
                  ))))
    (aset op 6 ; [/2]
          (lambda (state)
            (setf (puz-state-disp state)
                  (number-to-string (floor (string-to-number (puz-state-disp state)) 2))
                  )))
    (aset op 7 ; [*8]
          (lambda (state)
            (setf (puz-state-disp state)
                  (number-to-string (* (string-to-number (puz-state-disp state)) 8))
                  )))
    (aset op 8 ; [7]
          (lambda (state)
            (setf (puz-state-disp state)
                  (if (equal (puz-state-disp state) "0")
                      "7"
                    (concat (puz-state-disp state) "7")))))
    op))




(let ((a "123")
      (s (make-puz-state))
      (op (puz--define-op))
      )
  (setf (puz-state-disp s ) "0")
  ;(funcall (aref op 3) s )
  (funcall (aref op 8) s )
  s
  )



(defvar puz-opcodes nil
  "Global opcode table.")
(setq puz-opcodes (puz--define-op))


(defun puz-solve-part1 (parsed)
  "Solve Part 1 using PARSED."
  (let (())
    nil
  ))

(message "Solution for part 1 is = %S" (puz-solve-part1  (puz-parse)))
;;(aoc-submit-answer (puz-solve-part1 (puz-parse)) 1)

(defun puz-solve-part2 (parsed)
  "Solve Part 2 using PARSED."
  (let (())
    nil
    ))

(message "Solution for part 2 is = %S" (puz-solve-part2 (puz-parse)))
;; (aoc-submit-answer (puz-solve-part2 (puz-parse)) 2)


;;; puz_05.el ends here
