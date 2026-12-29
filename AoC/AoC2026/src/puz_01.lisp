;; AOC 2026 DAY 1, rewrite in SBCL

(defun puz-parse (file)
  "Problem specific parse puzzle input, FILE, returns list of numbers."
  (with-open-file (stream file)
    (loop for line = (read-line stream nil)
          while line
          collect (parse-integer line))))

(defun puz-solve ()
  "Solve both parts, results are pretty printed to the REPL."
  (let* ((dat (puz-parse "../data/01_data.dat"))
         (counted (make-array (1+ (apply #'max dat)) :initial-element (cons 0 0)))
         (find-prod (lambda (predicate n)
                      (stable-sort counted predicate :key #'cdr) ; does sort or stable-sort matter here?  
                      (reduce #'* (map 'vector #'car (subseq (remove-if-not (lambda (x) (plusp (cdr x))) counted) 0 n))))))
    (mapc (lambda (n) (setf (aref counted n) (cons n (1+ (cdr (aref counted n)))))) dat)
    (format t "~%RESULTS ~%")
    (format t "Part 1: ~A ~%" (funcall find-prod '> 3))
    (format t "Part 2: ~A ~%" (funcall find-prod '< 3))))

(puz-solve)

;; Second version after AI code review, trying to improve the use of CL-features

(defun puz-solve-cleaned (file)
  "Solve both parts, results are pretty printed to the REPL.
After AI code review, but still my own code."
  (let* ((dat (puz-parse file))
         ;; reduce is better than apply on potential large arrays.
         (counted (make-array (1+ (reduce #'max dat)) :initial-element (cons 0 0))))
    ;; flet is nice as we do not need the funcall, but introduces an extra let/flet wrapping
    (flet ((find-prod (predicate n)
             ;; Stable sort is best, keep order of equal entities
             (stable-sort counted predicate :key #'cdr) 
             ;; Reduce takes key and end, much nicer.
             ;; remove is better, and also takes key
             (reduce #'* (remove 0 counted :key #'cdr) :key #'car :end n)))
      (mapc (lambda (n) (setf (aref counted n) (cons n (1+ (cdr (aref counted n)))))) dat)
      ;; ~& is a newline if needed.
      (format t "~&RESULTS ~%")
      (format t "Part 1: ~A ~%" (find-prod #'> 3))
      (format t "Part 2: ~A ~%" (find-prod #'< 3)))))

(puz-solve-cleaned "../data/01_data.dat")
