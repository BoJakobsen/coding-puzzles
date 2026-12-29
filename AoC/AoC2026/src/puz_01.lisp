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
    (format t "Part 2: ~A ~%" (funcall find-prod '< 3))
    ))

(puz-solve)

