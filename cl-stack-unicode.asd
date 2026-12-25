;;; unicode-protocol plus the best backend this Lisp and platform have, in the
;;; stack's order (cl-stack#932): a cl-stack backend, then the implementation's
;;; own tables, then pure Lisp. The feature expressions are resolved for the
;;; Lisp that loads (and, with cl-repo, installs) the system; unicode-protocol's
;;; registry then picks by tier, whatever the load order.
;;;
;;; ICU4C natives come from cl-stack-icu's overlays: macOS arm64, Linux x86-64
;;; and arm64, Windows x86-64; through CFFI on SBCL, CCL and ECL. ABCL uses
;;; ICU4J. Keep the platform list in step with cl-stack-icu's :overlays.

(defsystem "cl-stack-unicode"
  :version "0.1.1"
  :description "unicode-protocol with the best backend for this Lisp: ICU, then the implementation's tables, then pure Lisp"
  :author "Nikolai Matiushev"
  :license "MIT"
  :depends-on (
               ;; 0.1.1: break positions are Lisp string indices (unicode-protocol#17)
               (:version "unicode-protocol" "0.2.2")
               ;; Tier 1: ICU4C (cl-stack-icu natives) on SBCL, CCL, ECL.
               (:feature (:and (:or :sbcl :ccl :ecl)
                               (:or (:and (:or :darwin :macos) (:or :arm64 :aarch64))
                                    (:and :linux (:or :x86-64 :x86_64 :arm64 :aarch64))
                                    (:and (:or :windows :win32 :mswindows)
                                          (:or :x86-64 :x86_64 :amd64))))
                (:version "unicode-backend-icu" "0.2.1"))
               ;; Tier 1 on ABCL: ICU4J.
               (:feature :abcl (:version "unicode-backend-icu4j" "0.2.0"))
               ;; Tier 2: SBCL's own tables, where ICU has no natives.
               (:feature (:and :sbcl
                               (:not (:or (:and (:or :darwin :macos) (:or :arm64 :aarch64))
                                          (:and :linux (:or :x86-64 :x86_64 :arm64 :aarch64))
                                          (:and (:or :windows :win32 :mswindows)
                                                (:or :x86-64 :x86_64 :amd64)))))
                (:version "unicode-backend-sbcl" "0.3.0"))
               ;; Tier 3: pure Lisp, only where no ICU is loaded: the last resort
               ;; on other Lisps, and on SBCL the capabilities its tables lack
               ;; (IDNA).
               (:feature (:not (:or :abcl
                                    (:and (:or :sbcl :ccl :ecl)
                                          (:or (:and (:or :darwin :macos) (:or :arm64 :aarch64))
                                               (:and :linux (:or :x86-64 :x86_64 :arm64 :aarch64))
                                               (:and (:or :windows :win32 :mswindows)
                                                     (:or :x86-64 :x86_64 :amd64))))))
                (:version "unicode-backend-cl-unicode" "0.5.0")))
  :in-order-to ((test-op (test-op "cl-stack-unicode/tests"))))

(defsystem "cl-stack-unicode/tests"
  :depends-on ("cl-stack-unicode" "unicode-protocol/conformance" (:version "rove" "0.15.1") (:version "rove-fixtures" "0.1.2"))
  :pathname "tests"
  :serial t
  :components ((:file "package")
               (:file "selection-test"))
  ;; Own tests, then the shared unicode-protocol suite against the backend the
  ;; registry picks on this Lisp.
  :perform (test-op (o c)
             (let ((own (symbol-call :rove :run c))
                   (shared (symbol-call :rove :run
                                        (find-system "unicode-protocol/conformance"))))
               (unless (and own shared)
                 (error "tests failed for ~A" (component-name c))))))
