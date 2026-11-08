;; -*- lexical-binding: t; -*-

;; Start a fresh daemon with EMACS_PROFILE=1 to profile initialization.
(when (getenv "EMACS_PROFILE")
  (require 'profiler)
  (profiler-start 'cpu)
  (add-hook 'elpaca-after-init-hook ; native alternative: 'emacs-startup-hook.
            (lambda ()
              (profiler-stop)
              (profiler-report))))

(setq package-enable-at-startup nil) ;; don't make installed packages available before loading init.el.

(setq load-prefer-newer t)
(setq native-comp-jit-compilation t) ;; native-compile .elc files asynchronously.
(setq native-comp-async-query-on-exit t)
(setq package-native-compile t)

(setq gc-cons-threshold (* 16 1024 1024))
(setq gc-cons-percentage 0.1)
(run-with-idle-timer 5 t #'garbage-collect)
(setq garbage-collection-messages nil)

(when (and (eq system-type 'gnu/linux)
           (file-readable-p "/proc/sys/fs/pipe-max-size"))
  (setq read-process-output-max
        (with-temp-buffer
          (insert-file-contents "/proc/sys/fs/pipe-max-size")
          (string-to-number (buffer-string)))))

(setq inhibit-compacting-font-caches t)

;; https://github.com/d12frosted/homebrew-emacs-plus/issues/323
;; (defun homebrew-gcc-paths ()
;;   "Return GCC library paths from Homebrew installations.
;; Detects paths for gcc and libgccjit packages to be used in LIBRARY_PATH."
;;   (let* ((paths '())
;;          (brew-bin (executable-find "brew")))

;;     (when brew-bin
;;       ;; Get gcc paths.
;;       (let* ((gcc-prefix (string-trim
;;                           (shell-command-to-string
;;                            (concat brew-bin " --prefix gcc"))))
;;              (gcc-lib-current (expand-file-name "lib/gcc/current" gcc-prefix)))
;;         (push gcc-lib-current paths)

;;         ;; Find apple-darwin directory.
;;         (let* ((default-directory gcc-lib-current)
;;                (arch-dirs (file-expand-wildcards "gcc/*-apple-darwin*/*[0-9]")))
;;           (when arch-dirs
;;             (push (expand-file-name
;;                    (car (sort arch-dirs #'string>)))
;;                   paths))))

;;       ;; Get libgccjit paths
;;       (let* ((jit-prefix (string-trim
;;                           (shell-command-to-string
;;                            (concat brew-bin " --prefix libgccjit"))))
;;              (jit-lib-current (expand-file-name "lib/gcc/current" jit-prefix)))
;;         (push jit-lib-current paths)))

;;     (nreverse paths)))

;; (defun setup-macos-native-comp-library-paths ()
;;   "Set up LIBRARY_PATH for native compilation on macOS.
;; Includes Homebrew GCC paths and CommandLineTools SDK libraries."
;;   (let* ((existing-paths (split-string (or (getenv "LIBRARY_PATH") "") ":" t))
;;          (gcc-paths (homebrew-gcc-paths))
;;          (clt-paths '("/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/usr/lib"))
;;          (unique-paths (delete-dups
;;                         (append existing-paths gcc-paths clt-paths))))

;;     (setenv "LIBRARY_PATH" (mapconcat #'identity unique-paths ":"))))

;; ;; Set up library paths for native compilation on macOS.
;; (when (eq system-type 'darwin)
;;   (setup-macos-native-comp-library-paths))

(advice-add 'display-startup-echo-area-message :override #'ignore)
