;;; aoc-functions.el --- Advent of Code functions (boj@boj.dk)  -*- lexical-binding: t; -*-

;;; Commentary:
;; 
;; Helper functions specific for AoC workflow
;;
;; Remember to byte-compile after changes: (byte-compile-file "f.el")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Requirements
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(require 'cl-lib)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Loader functions
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;; Code:

(defmacro puz-loaders (path day)
  "Defines puz-load-data and puz-load-testdata loading PATH + `DAY_data.dat' and `DAT_testdata.dat'."
  `(progn
     (defun puz-load-data ()
       ,(format "Load day %02d real input." day )
       (interactive)
       (puz-load (concat ,path "/" (format "%02d_data.dat" ,day)))
       (message ,(format "Load day %02d: real input." day))
       )
     (defun puz-load-testdata ()
       ,(format "Load day %02d test input." day )
       (interactive)
       (puz-load (concat ,path "/" (format "%02d_testdata.dat" ,day)))
     (message ,(format "Load day %02d: test input." day)))))

(keymap-set global-map "C-c p d" #'puz-load-data )
(keymap-set global-map "C-c p t" #'puz-load-testdata)
(keymap-set global-map "C-c p r" #'puz-reset)
(keymap-set global-map "C-c p c" #'puz-compile-all)


(provide 'aoc-functions)
;;; aoc-functions.el ends here
