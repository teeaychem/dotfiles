;;; clangd-tools.el --- Discover Clang drivers for clangd -*- lexical-binding: t; -*-

;;; Commentary:

;; Find Clang driver paths for clangd's --query-driver allowlist, including
;; versioned executables, symlinks and matching cc/c++ aliases.
;;
;; Also provides `clangd-tools-clang-tidy-project', which runs run-clang-tidy
;; over every translation unit in compile_commands.json.

;;; Code:

(require 'cl-lib)
(require 'subr-x)
(require 'project)
(require 'compile)

(defun clangd-tools--path-variants (path)
  "Return PATH and its canonical path when PATH is executable."
  (when (and path (file-executable-p path)) (delete-dups (list (expand-file-name path) (file-truename path)))))

(defun clangd-tools--find-executables (names directories)
  "Find executable NAMES in DIRECTORIES and on `exec-path'."
  (let ((local (cl-loop for directory in directories
                        append (cl-loop for name in names
                                        for path = (expand-file-name name directory)
                                        when (file-executable-p path)
                                        collect path)))
        (on-path (delq nil (mapcar #'executable-find names))))
    (delete-dups (append local on-path))))

(defun clangd-tools--compiler-names (clangd)
  "Return standard compiler names matching CLANGD's version, if any."
  (let (versioned)
    (dolist (path (clangd-tools--path-variants clangd))
      (when-let* ((name (file-name-nondirectory path))
                  ((string-match "\\`clangd\\(.+\\)\\'" name))
                  (suffix (match-string 1 name)))
        (push (concat "clang" suffix) versioned)
        (push (concat "clang++" suffix) versioned)))
    (delete-dups (append '("clang" "clang++") (nreverse versioned)))))

(defun clangd-tools--compiler-aliases (drivers directories)
  "Find cc/c++ aliases in DIRECTORIES and `exec-path' that resolve to DRIVERS."
  (let ((canonical-drivers (mapcar #'file-truename drivers)))
    (cl-loop for alias in (clangd-tools--find-executables '("cc" "c++") directories)
             when (member (file-truename alias) canonical-drivers)
             collect alias)))

;;;###autoload
(defun clangd-tools-query-drivers (clangd)
  "Return trusted Clang driver paths associated with CLANGD.

Both the symlink spelling and canonical path are included because compilation databases may use either.
`cc' and `c++' are included only when they resolve to one of the discovered Clang drivers."
  (let* ((clangd-paths (clangd-tools--path-variants clangd))
         (directories (delete-dups (mapcar #'file-name-directory clangd-paths)))
         (names (clangd-tools--compiler-names clangd))
         (drivers (clangd-tools--find-executables names directories))
         (aliases (clangd-tools--compiler-aliases drivers directories)))
    (delete-dups (mapcan #'clangd-tools--path-variants (append drivers aliases)))))

;;; Project-wide clang-tidy

(defvar clangd-tools-compilation-database-dirs
  '("." "build" "build/debug" "build/release" "out" "cmake-build-debug" "cmake-build-release")
  "Directories, relative to the project root, searched for compile_commands.json.")

(defun clangd-tools--project-root ()
  "Return the current project root, or `default-directory'."
  (if-let* ((project (project-current))) (project-root project) default-directory))

(defun clangd-tools--compilation-database-dir (root)
  "Return the directory under ROOT containing compile_commands.json, or prompt for one."
  (or (cl-loop for dir in clangd-tools-compilation-database-dirs
               for path = (expand-file-name dir root)
               when (file-exists-p (expand-file-name "compile_commands.json" path))
               return path)
      (read-directory-name "Directory containing compile_commands.json: " root nil t)))

;;;###autoload
(defun clangd-tools-clang-tidy-project (&optional files-regexp)
  "Run run-clang-tidy over the current project in a `compilation-mode' buffer.

Uses compile_commands.json and the project's .clang-tidy config.
With a prefix argument, prompt for FILES-REGEXP to restrict the run to matching files."
  (interactive (list (when current-prefix-arg (read-string "Files regexp: "))))
  (let* ((root (clangd-tools--project-root))
         (database (clangd-tools--compilation-database-dir root))
         (runner (or (executable-find "run-clang-tidy") (user-error "run-clang-tidy not found on exec-path")))
         (default-directory root)
         (command (mapconcat #'shell-quote-argument
                             (append (list runner "-quiet" "-p" (file-local-name (expand-file-name database)))
                                     (and files-regexp (not (string-empty-p files-regexp)) (list files-regexp)))
                             " ")))
    (compilation-start command 'compilation-mode (lambda (_) (format "*clang-tidy: %s*" (file-name-nondirectory (directory-file-name root)))))))

(provide 'clangd-tools)
;;; clangd-tools.el ends here
