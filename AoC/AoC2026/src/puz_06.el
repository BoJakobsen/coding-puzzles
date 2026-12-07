;;; puz_06.el --- AOC 2026 Day 06 -*- lexical-binding: t; -*-

;;; Commentary:
;; Advent of Code puzzle 2026 Day 06

;;; Code:

;; Reset all AOC (puz- name-space) and unload aoc-functions
(puz-reset)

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
(puz-loaders "../data" 06)

;; loads current data into *puz-scratch* buffer.
(puz-load-data) ; 

;; For grid problem
; (puz-grid-init); sets puz-grid-n-cols, puz-grid-n-rows, puz-grid-offsets (8- nab)

;; Problem specific parser
(defun puz-parse ()
  "Parse `*puz-scratch*' into a hash-table of all nodes and their connections."
  (with-current-buffer "*puz-scratch*"
    (let ((puz-string (buffer-string))
          (graph (make-hash-table)))
      (cl-loop for (a bs) in (mapcar (lambda (c) (split-string c "-"  t) )
                                     (split-string puz-string "\n" t))
               for blist = (mapcar #'string-to-number (split-string bs "," t ))
               do (puthash (string-to-number a) (seq-uniq (append (gethash a graph nil) blist)) graph))
      (cl-loop for k being the hash-keys of graph using (hash-values v)
               do (cl-loop for n in v
                           do (puthash n (seq-uniq (append (gethash n graph nil) (list k))) graph)))
      graph)))

;(puz-parse)

(defun puz-bfs (graph a b)
  (let* ((fifo-front (list (list a (list a))))
         (fifo-end nil)
         (visited (make-hash-table)))
    (puthash a t visited)
    (cl-loop while fifo-front
             for (next path) = (pop fifo-front)
             if (= next b)
             return  path
             do (cl-loop for nab in (gethash next graph)
                         unless (gethash nab visited)
                         do (puthash nab t visited)
                         and do (push (list nab (append path (list nab))) fifo-end))
             unless fifo-front  ;; elisp trick for a fifo buffer using native functions
             do (setq fifo-front (reverse fifo-end))
             and do (setq fifo-end nil))))


;; (defun puz-wrap1 ()
;;     (interactive)  
;;     (puz-solve-part1  (puz-parse)))
;; (keymap-set global-map "C-c p 1" #'puz-wrap1 )


; Maybe a bit chopped up solution, with to many intermittent vars. 
(defun puz-solve-part1 (parsed)
  "Solve Part 1 using PARSED." 
  (let ((graph parsed)
        (cor nil)
        (edg nil)
        (ordered-edges nil)
        (midt-points nil))
    ;; find edges and corners 
    (cl-loop for k being the hash-keys of graph using (hash-values v)
             if (= 2 (length v))
             do (push k cor)
             if (= 3 (length v))
             do (push k edg))
    ;; Find edges each starts at one corner, and the list is ordered
    (setq ordered-edges (cl-loop with first = (car cor)
                                 with front = first
                                 with last = (car (gethash front graph))
                                 while front
                                 collect front into edge
                                 for next = (car (seq-intersection (append edg cor) (remq last (gethash front graph))))
                                 if (memq next cor)
                                 collect edge
                                 and do (setq edge nil) end
                                 if (/=  next first)
                                 do (setq last front)
                                 and do (setq front next)
                                 else do (setq front nil)
                                 ))
    ;; find the ordered set of middle points 
    (setq midt-points (mapcar  (lambda (e) (nth (/ (length e) 2) e )) ordered-edges))
    ;; now the center is on the intersection of shortest path between adjacent mid points
    (message "%s" (car (seq-intersection
                   (puz-bfs graph (nth 0 midt-points) (nth 2 midt-points))
                   (puz-bfs graph (nth 1 midt-points) (nth 3 midt-points)))))))

(message "Solution for part 1 is = %S" (puz-solve-part1  (puz-parse)))
;; (aoc-submit-answer (puz-solve-part1 (puz-parse)) 1)

(defun puz-wrap2 ()
    (interactive)  
    (puz-solve-part2  (puz-parse))
    )
(keymap-set global-map "C-c p 2" #'puz-wrap2 )


; 
(defun puz-solve-part2 (parsed)
  "Solve Part 1 using PARSED." 
  (let ((graph parsed)
        (grid  (make-hash-table :test 'equal))
        (cor nil)
        (edg nil)
        (ordered-edges nil)
        (midt-points nil))
    ;; find edges and corners 
    (cl-loop for k being the hash-keys of graph using (hash-values v)
             if (= 2 (length v))
             do (push k cor)
             if (= 3 (length v))
             do (push k edg))
    ;; Find edges each starts at one corner, and the list is ordered
    (setq ordered-edges (cl-loop with first = (car cor)
                                 with front = first
                                 with last = (car (gethash front graph))
                                 while front
                                 collect front into edge
                                 for next = (car (seq-intersection (append edg cor) (remq last (gethash front graph))))
                                 if (memq next cor)
                                 collect next into edge
                                 and collect edge
                                 and do (setq edge nil) end
                                 if (/=  next first)
                                 do (setq last front)
                                 and do (setq front next)
                                 else do (setq front nil)
                                 ))
    ;; fill out the grid starting at one of the edge
    (cl-loop with top = (nth 1 ordered-edges)
             for x from 0 below (length top)
             do (puthash (cons x 0) (nth x top) grid)
             )
    (cl-loop for y from 1 below 3;(length (nth 1 ordered-edges))
             do (cl-loop for x from 0 below (length (nth 1 ordered-edges))
                         for above = (gethash (cons x (1- y)) grid)
                         for this = (car (seq-difference (gethash above graph) (hash-table-values grid)))
                         do  (puthash (cons x y) this grid)))
    ;; We now just need to find the affine transformation
    ;; x2   =  a11  a12    x1    +  c1
    ;; y2      a21  a22    x2       c2
    ;; So 6 unknown and 6 equations.
    
    ))

(calc-eval "inv([[2,3,4],[5,6,7],[3,5,6]]) * [6,7,8]")

;; - The light with ID =1= goes at coordinates =47,30=.
;; - The light with ID =2= goes at coordinates =29,59=.
;; - The light with ID =3= goes at coordinates =56,35=.


(message "Solution for part 2 is = %S" (puz-solve-part2 (puz-parse)))
;; (aoc-submit-answer (puz-solve-part2 (puz-parse)) 2)


;;; puz_06.el ends here
