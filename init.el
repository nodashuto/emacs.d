;; -*- lexical-binding: nil; -*-
;; (defconst emacs-start-time (current-time))

;; Disable start up splash screen
;; (setq inhibit-splash-screen t)

;; maximize screen on startup
;;(add-hook 'window-setup-hook 'toggle-frame-maximized)


(tool-bar-mode -1)
(menu-bar-mode -1)
(scroll-bar-mode -1)
(column-number-mode 1)
(global-display-line-numbers-mode)

;; (global-hl-line-mode 1)
(global-font-lock-mode t)

(require 'package)

;; Add MELPA and others
(setq package-archives
      '(("gnu"   . "https://elpa.gnu.org/packages/")
        ("melpa" . "https://melpa.org/packages/")
	("org" . "https://orgmode.org/elpa/")))

(require 'package)
(add-to-list 'package-archives
             '("melpa-stable" . "http://stable.melpa.org/packages/") t)
;; Initialize package system
(package-initialize)

;; Refresh package list if necessary and install Gruber Darker
(unless (package-installed-p 'gruber-darker-theme)
  (unless package-archive-contents
    (package-refresh-contents))
  (package-install 'gruber-darker-theme))


(load-theme 'gruber-darker t)

;; Set cursor color 
;;(set-cursor-color "#ffff55")


;; 日本語対応の等幅フォント
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(default ((t (:family "Migu 1M" :foundry "outline" :slant normal :weight regular :height 140 :width normal)))))

(prefer-coding-system 'utf-8)

;; Disable sound
(setq ring-bell-function 'ignore)

;; Trash files instead of deleting
(setq delete-by-moving-to-trash t)

;; Enable automatic pair parens en quotes
(use-package electric
  :config
  (electric-pair-mode 1)
  )


;; electric pairs
;; make electric-pair-mode work on more brackets
(setq electric-pair-pairs
      '(
        (?\" . ?\")
        (?\{ . ?\})))

;;
;; AUCTeX (LaTeX, TeX)
;; https://texwiki.texjp.org/?AUCTeX
;;

;; Installing AUCTeX
(use-package tex
  :ensure auctex)

;; add some info when you create new .tex file
;;(setq TeX-auto-save t)
;;(setq TeX-parse-self t)
;;(setq-default TeX-master nil)

;; automatically insert  $...$ in plain tex files,
;; and \( ... \) in LaTeX by pressing "$"
(add-hook 'plain-TeX-mode-hook
	  (lambda () (set (make-local-variable 'TeX-electric-math)
			  (cons "$" "$"))))
(add-hook 'LaTeX-mode-hook
	  (lambda () (set (make-local-variable 'TeX-electric-math)
			  (cons "\\( " " \\)"))))

(defun my/org-electric-math ()
  (when (and (eq last-command-event ?$)
             (derived-mode-p 'org-mode))
    (delete-char -1)
    (insert "\\(  \\)")
    (backward-char 3)))

(add-hook 'org-mode-hook
          (lambda ()
            (add-hook 'post-self-insert-hook
                      #'my/org-electric-math nil t)))

;; Compile .tex file using latexmk
;; Set LuaLaTeXmk as default of C-c C-c
;; You should use mode-hook
(add-hook 'LaTeX-mode-hook
          (lambda ()
            (setq TeX-command-default "LuaLaTeXmk")))
;; Add LuaLaTeX' build commands written in the latexmk to TeX command list in Emacs lisp
(add-hook 'LaTeX-mode-hook
          (function (lambda ()
                      (add-to-list 'TeX-command-list
                                   '("LuaLaTeXmk"
                                     "latexmk -lualatex -synctex=1 -interaction=nonstopmode -file-line-error %s"
                                     TeX-run-TeX nil (latex-mode) :help "Run LuaLaTeXmk")))))


(require 'rust-mode)
(add-hook 'rust-mode-hook 'eglot-ensure)
;;(add-to-list 'eglot-server-programs
;;             '((rust-ts-mode rust-mode) .
;;               ("rust-analyzer" :initializationOptions (:check (:command "clippy")))))

;; org-mode
(use-package org)

;; Change the Ellipsis in org-mode
(setq org-ellipsis "⤵")

;; Improved version of org-bullets
(require 'org-superstar)
(add-hook 'org-mode-hook
          (lambda ()
            (org-superstar-mode 1)))


;; Set different bullets, with one getting a terminal fallback.
(setq org-superstar-headline-bullets-list
      '("◉" "○" "●" "✿" "♢"))

;; hide emphasis markers
(setq org-hide-emphasis-markers t)

(setq org-insert-heading-respect-content t)

;;; for org export markdown
(require 'ox-md)


;; Install and configure Magit
(use-package magit
  :ensure t)

;; magit shortcut
(define-key global-map (kbd "C-x g") 'magit-status)
(define-key global-map (kbd "C-c g") 'magit-dispatch)
(define-key global-map (kbd "C-c f") 'magit-file-dispatch)


;;(message "Emacs started in %.2f seconds"
         ;;(float-time (time-subtract (current-time) emacs-start-time)))
(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(package-selected-packages
   '(auctex doom-themes emacsql gruber-darker-theme magit markdown-mode
	    multiple-cursors org-bullets org-cliplink org-roam
	    org-roam-ui org-superstar pdf-tools rust-mode
	    smart-mode-line-powerline-theme solarized-theme)))

(use-package org-roam
  :ensure t
  :custom
  (org-roam-directory "~/org-roam")
  (org-roam-completion-everywhere t)
  :bind (("C-c n l" . org-roam-buffer-toggle)
	 ("C-c n f" . org-roam-node-find)
	 ("C-c n i" . org-roam-node-insert)
	 :map org-mode-map
	 ("C-M-i" . completion-at-point)
	 )

  :config
  (org-roam-setup))

(setq org-roam-capture-templates
      '(("d" "default" plain
         "%?"
         :target
         (file+head "nodes/%<%Y%m%d%H%M%S>-${slug}.org"
                    "#+title: ${title}\n#+author: \n#+filetags: \n#+options: toc:nil \\n:t\n\n")
         :unnarrowed t)))




;; (setq org-startup-with-latex-preview -1)
(setq org-format-latex-options
      (plist-put org-format-latex-options :scale 1.6))

(add-hook 'org-mode-hook
          (lambda ()
            (setq-local org-use-sub-superscripts '{})
            (setq-local org-pretty-entities nil)))

(setq org-pretty-entities nil)


;; C-c e to insert equation*
;; C-u C-c e to insert align*
(defun my/org-insert-math-env (&optional beg end env)
  "Insert a LaTeX math environment in Org mode.
Defaults to `equation*'. With a prefix arg (C-u), inserts `align*'.
If the region is active, wrap BEG..END inside the environment."
  (interactive
   (list (when (use-region-p) (region-beginning))
         (when (use-region-p) (region-end))
         (if current-prefix-arg "align*" "equation*")))
  (atomic-change-group
    (if (and beg end)
        (let ((content (string-trim (buffer-substring-no-properties beg end))))
          (delete-region beg end)
          (unless (bolp) (insert "\n"))
          (insert (format "\\begin{%s}\n%s\n\\end{%s}\n" env content env))
          (forward-line -1)
          (org-indent-line))
      (unless (bolp) (insert "\n"))
      (insert (format "\\begin{%s}\n\n\\end{%s}\n" env env))
      (forward-line -2)
      (org-indent-line))))

(with-eval-after-load 'org
  (define-key org-mode-map (kbd "C-c e") #'my/org-insert-math-env))

(use-package markdown-mode
  :ensure t
  :mode ("README\\.md\\'" . gfm-mode)
  :init (setq markdown-command "multimarkdown")
  :bind (:map markdown-mode-map
         ("C-c C-e" . markdown-do)))
