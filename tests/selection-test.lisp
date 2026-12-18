(in-package #:cl-stack-unicode/tests)

;;; Which backend a plain (asdf:load-system "cl-stack-unicode") gives on this
;;; Lisp and platform (cl-stack#932).

(defun icu-platform-p ()
  (uiop:featurep '(:and (:or :sbcl :ccl :ecl)
                   (:or (:and (:or :darwin :macos) (:or :arm64 :aarch64))
                        (:and :linux (:or :x86-64 :x86_64 :arm64 :aarch64))
                        (:and (:or :windows :win32 :mswindows)
                              (:or :x86-64 :x86_64 :amd64))))))

(defun class-name-of (object)
  (and object (string-downcase (symbol-name (class-name (class-of object))))))

(deftest a-backend-is-chosen
  (let ((backend (default-unicode-backend)))
    (ok backend "something is registered and available")
    (ok (null *unicode-backend*) "nothing is set explicitly")))

(deftest tier-one-where-it-exists
  (let ((backend (default-unicode-backend)))
    (cond ((uiop:featurep :abcl)
           (ok (equal "icu4j-backend" (class-name-of backend))))
          ((icu-platform-p)
           (ok (equal "icu-backend" (class-name-of backend)))
           (ok (eq :cl-stack (backend-tier backend))))
          ((uiop:featurep :sbcl)
           (ok (equal "sbcl-backend" (class-name-of backend)))
           (ok (eq :native (backend-tier backend))))
          (t
           (ok (equal "cl-unicode-backend" (class-name-of backend)))
           (ok (eq :pure-lisp (backend-tier backend)))))))

(deftest only-what-is-needed-is-loaded
  ;; The last tier stays out where ICU is loaded.
  (when (or (icu-platform-p) (uiop:featurep :abcl))
    (ok (null (asdf:component-loaded-p "unicode-backend-cl-unicode")))
    (ok (null (asdf:component-loaded-p "unicode-backend-sbcl")))))

(deftest every-core-capability-has-a-backend
  (dolist (capability '(:properties :normalize :casefold :idna :script))
    (ok (default-unicode-backend capability)
        (format nil "~s has a backend" capability))))

(deftest answers
  (ok (string= "strasse" (casefold "Straße")))
  (ok (eq :lu (general-category #\A)))
  (ok (string= "xn--bcher-kva.de" (idna-name-to-ascii "bücher.de"))))
