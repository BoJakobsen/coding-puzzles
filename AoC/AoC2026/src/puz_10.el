;;; puz_10.el --- AOC 2026 Day 10 -*- lexical-binding: t; -*-

;;; Commentary:
;; Advent of Code puzzle 2026 Day 10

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
(require 'heap)

;; (Macro) define (puz-load-data) (C-c p d) and
;;                (puz-load-testdata) (C-c p t)
(puz-loaders "../data" 10)

;; loads current data into *puz-scratch* buffer.
(puz-load-data) ; 


;; Problem specific parser
(defun puz-parse ()
  "Parse `*puz-scratch*'."
  (with-current-buffer "*puz-scratch*"
    (let ((puz-string (buffer-string))
          )
      (mapcar (lambda (l) (split-string l "\n" t)  )(string-split puz-string "\n\n" t   ))
         )))

;(puz-parse)


(defun puz-grid-to-vec-init-from-list (data pad-char)
  "Generates a vector representation of the grid, padded with 1. PAD-CHAR on all boundaries.
Updates `puz-grid-n-cols', `puz-grid-n-rows', `puz-grid-offsets'.
Returns the vectorized grid."
  (setq puz-grid-n-cols (length (car data)))
  (setq puz-grid-n-rows (length data))
  (setq puz-grid-stride (+ 2 puz-grid-n-cols))
  (let* ((padded  (cl-loop for line in data
                           collect (vconcat (list pad-char)  line (list pad-char))))
         (padding (make-vector (length (seq-elt padded 0 )) pad-char)))
    ;(message "Grid size. n-cols: %d, n-rows: %d" puz-grid-n-cols puz-grid-n-rows)
    (apply #'vconcat (append (push padding padded) (list padding)))))

;(puz-grid-to-vec-init-from-list (car (puz-parse)) ?# )

(defun puz-bfs-grid (vgrid a b)
  (let* ((fifo-front (list (list a 0)))
         (fifo-end nil)
         (visited (make-hash-table)))
    (puthash a t visited)
    (cl-loop while fifo-front
             for (next steps) = (pop fifo-front)
             if (= next b)
             return steps
             do (cl-loop for nab in (puz-grid-vector-find-nab vgrid next ?. ?S)
                         unless (gethash nab visited)
                         do (puthash nab t visited)
                         and do (push (list nab (1+ steps)) fifo-end))
             unless fifo-front  ;; elisp trick for a fifo buffer using native functions
             do (setq fifo-front (reverse fifo-end))
             and do (setq fifo-end nil))))

(defun puz-solve-part1 (parsed)
  "Solve Part 1 using PARSED."
  (apply #'* (cl-loop for data in parsed
                      for vgrid = (puz-grid-to-vec-init-from-list data ?# )
                      for starts = (seq-positions vgrid ?@)
                      for ends = (seq-positions vgrid ?S)
                      do (puz-grid-offsets-4nab)
                      collect (cl-loop for a in starts
                                       for b in ends
                                       sum (puz-bfs-grid vgrid a b)))))

(defun puz-wrap1 ()
  (interactive)
  (puz-solve-part1  (puz-parse)))
(keymap-set global-map "C-c p 2" #'puz-wrap2 )

(message "Solution for part 1 is = %S" (puz-solve-part1  (puz-parse)))
;(aoc-submit-answer (puz-solve-part1 (puz-parse)) 1)



(defun puz-bfs-grid-vec (vgrid a b)
  (let* ((a (vconcat a))
         (b (vconcat b))
         (nrob (1- (length a)))
         (fifo-front (list (list a 0)))
         (fifo-end nil)
         (visited (make-hash-table :test 'equal))
         (nab (make-vector (length a) 0)))
    (puthash (seq-copy a) t visited)
    ;(message "%s %s %s" a b visited)
    (cl-loop while fifo-front
             for (next steps) = (pop fifo-front)
             ;do (message "%s" next)
             if (equal next b)
             return steps
             do (cl-loop for n in puz-grid-offsets
                         do (cl-loop for k from 0 to nrob
                                     if (= ?# (aref vgrid (+ n (aref next k))))
                                     do (aset nab k (aref next k))
                                     else do (aset nab k (+ n (aref next k))))
                         unless (gethash nab visited)
                         do (puthash (seq-copy nab) t visited)
                         and do (push (list (seq-copy nab) (1+ steps)) fifo-end))
             unless fifo-front  ;; elisp trick for a fifo buffer using native functions
             do (setq fifo-front (seq-copy (reverse fifo-end)))
             and do (setq fifo-end nil))))

(defun puz-astar-like-grid-vec (vgrid a b)
  (let* ((a (vconcat a))
         (b (vconcat b))
         (nrob (1- (length a))) ; precalculate number of robots - 1
         (visited (make-hash-table :test 'equal))
         (nab (make-vector (length a) 0)) ; pre define vector for a nab
         (comp  (lambda (a b) (< (car a) (car b))))
         (queue (make-heap comp))
         (heuristic (lambda (p) (seq-min (cl-mapcar (lambda (p1 b1) (puz-grid-vector-pos-difference p1 b1)) p b)))))
    (heap-add queue (list (funcall heuristic a) 0  (seq-copy a)))
    (puthash (seq-copy a) 0 visited)
    (cl-loop until (heap-empty queue)
             for (f steps  next) = (heap-delete-root queue)
             ;do (message "%s %s %s" f steps next)
             if (equal next b)
             return steps
             do (cl-loop for n in puz-grid-offsets
                         do (cl-loop for k from 0 to nrob
                                     if (= ?# (aref vgrid (+ n (aref next k))))
                                     do (aset nab k (aref next k))
                                     else do (aset nab k (+ n (aref next k))))
                         if  (or (not (gethash nab visited)) (< (+ 1 steps) (gethash nab visited)))
                         do (puthash (seq-copy nab) (+ 1 steps)  visited)
                         and do (heap-add queue
                                          (list (+ 1 steps (funcall heuristic nab))
                                                (+ 1 steps)
                                                (seq-copy nab)))))))


(defun puz-solve-part2 (parsed)
  "Solve Part 2 using PARSED."
  (message "%s" (cl-loop for data in parsed
                      for vgrid = (puz-grid-to-vec-init-from-list data ?# )
                      for starts = (seq-positions vgrid ?@)
                      for ends = (seq-positions vgrid ?S)
                      do (puz-grid-offsets-4nab)
                      collect (puz-astar-like-grid-vec vgrid starts ends) into res
                      do (message "%s" res)
                      finally return res
           )))


;; test on first maze of test data
(benchmark-call 'puz-wrap2 10 )
;; base version  2.3
;; optimize using vectors: 0.4
;; just using a queue : 1.1  
;; A* line  0.7

(defun puz-wrap2 ()
  (interactive)
  (puz-solve-part2  (puz-parse)))
(keymap-set global-map "C-c p 2" #'puz-wrap2 )

(message "Solution for part 2 is = %S" (puz-solve-part2 (puz-parse)))
;; (aoc-submit-answer (puz-solve-part2 (puz-parse)) 2)


;;; puz_10.el ends here
