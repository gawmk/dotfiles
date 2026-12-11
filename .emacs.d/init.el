(require 'package)
(setq package-archives '(("melpa" . "https://melpa.org/packages/")
                         ("org"   . "https://orgmode.org/elpa/")
                         ("elpa"  . "https://elpa.gnu.org/packages/")))

(package-initialize)
(unless package-archive-contents
  (package-refresh-contents))

(unless (package-installed-p 'use-package)
  (package-install 'use-package))

(require 'use-package)
(setq use-package-always-ensure t)

;; general.el provides the `:general' use-package keyword used throughout,
;; so it has to be loaded before anything else (see Keybindings).
(use-package general :demand t)

(use-package org :load-path "~/.emacs.d/elpa/org-mode/lisp/")
(use-package org-latex-preview :load-path "~/.emacs.d/elpa/org-mode/lisp/"
  :config
  (plist-put org-latex-preview-appearance-options :zoom 1.0)

  ;; `org-latex-preview-mode' is built into Org and much faster/more
  ;; featured than org-fragtog.
  (add-hook 'org-mode-hook 'org-latex-preview-mode)
  (add-hook 'org-mode-hook #'org-latex-preview)

  (setq org-latex-preview-mode-display-live t)
  (setq org-latex-listings 'minted)
  (setq org-latex-preview-mode-update-delay 0.25))

;; Write backups to ~/.config/emacs/backup/
(setq backup-directory-alist '(("." . "~/.config/emacs/backup"))
      backup-by-copying      t  ; Don't de-link hard links
      version-control        t  ; Use version numbers on backups
      delete-old-versions    t  ; Automatically delete excess backups:
      kept-new-versions      20 ; how many of the newest versions to keep
      kept-old-versions      5) ; and how many of the old
(setq create-lockfiles nil)

;; Don't use "-ic": causes a "no job control in this shell" error
;; (setq shell-command-switch "-ic")

(setq use-dialog-box nil)

(add-to-list 'exec-path "~/.local/bin/")

;; Also revert dired (and other non-file) buffers, e.g. after
;; `async-shell-command' touch/mkdir.  Check every 0.5s instead of 5s;
;; must be set before the mode starts its timer.
(setq global-auto-revert-non-file-buffers t
      auto-revert-interval 0.5
      auto-revert-verbose t)        ; no "Reverting buffer" messages
(global-auto-revert-mode 1)

(recentf-mode 1)

(use-package which-key
  :init (which-key-mode)
  :diminish which-key-mode
  :config
  (setq which-key-idle-delay 0.3))

(use-package helpful
  :general
  ([remap describe-function] #'helpful-callable
   [remap describe-command]  #'helpful-command
   [remap describe-variable] #'helpful-variable
   [remap describe-key]      #'helpful-key))

(setq initial-scratch-message nil)
(setq inhibit-startup-screen t)

(scroll-bar-mode -1)
(tool-bar-mode -1)
(tooltip-mode -1)
(set-fringe-mode 10)                  ; padding
(menu-bar-mode -1)
(defun display-startup-echo-area-message ()
  (message ""))

(column-number-mode)                  ; column number in the mode line
(setq display-line-numbers t)
(add-hook 'prog-mode-hook 'display-line-numbers-mode)

(use-package olivetti
  :init
  (setq olivetti-body-width 100))

(use-package doom-themes
  :config
  (setq doom-themes-enable-bold t     ; if nil, bold is universally disabled
        doom-themes-enable-italic t)  ; if nil, italics is universally disabled

  ;; Enable flashing mode-line on errors
  (doom-themes-visual-bell-config)
  ;; Corrects (and improves) org-mode's native fontification.
  (doom-themes-org-config))

(set-face-attribute 'default nil :font "IosevkaComfy Nerd Font" :height 140 :weight 'semibold)
;; Relative heights (1.0 = same as `default'), so text-scale (C-x C-+,
;; org-present) also scales code blocks and tables.
(set-face-attribute 'variable-pitch nil :font "IosevkaComfyDuo NerdFont" :height 1.0 :weight 'semibold)
(set-face-attribute 'fixed-pitch nil :font "IosevkaComfy Nerd Font" :height 1.0 :weight 'semibold)

;; Transparency
(set-frame-parameter (selected-frame) 'alpha-background 85)
(add-to-list 'default-frame-alist '(alpha-background . 85))
(load-theme 'doom-gruvbox :no-confirm)

(add-hook 'org-mode-hook #'variable-pitch-mode)

(with-eval-after-load 'org
  (set-face-attribute 'org-table nil :inherit 'fixed-pitch)
  (set-face-attribute 'org-block nil :inherit 'fixed-pitch))

(use-package doom-modeline
  :init (doom-modeline-mode 1))
(use-package all-the-icons)

(defun gawmk/show-welcome-buffer ()
  "Show *Welcome* buffer."
  (with-current-buffer (get-buffer-create "*Welcome*")
    (setq truncate-lines t)
    (let* ((buffer-read-only)
           (image-path "~/sync/media/pics/wallpapers/shepherd.png")
           (image (create-image image-path))
           (size (image-size image))
           (height (cdr size))
           (width (car size))
           (top-margin (floor (/ (abs (- (window-height) height)) 2)))
           (left-margin (floor (/ (abs (- (window-width) width)) 2)))
           (prompt-title "Welcome to Emacs!"))
      (erase-buffer)
      (setq mode-line-format nil)
      (goto-char (point-min))
      (insert (make-string top-margin ?\n))
      (insert (make-string left-margin ?\s))
      (insert-image image)
      (insert "\n\n\n")
      (insert (make-string (floor (/ (- (window-width) (string-width prompt-title)) 2)) ?\s))
      (insert prompt-title))
    (setq cursor-type nil)
    (read-only-mode +1)
    (switch-to-buffer (current-buffer))
    ;; FIXME: evil's normal-state "q" (record macro) shadows this
    (general-def :keymaps 'local "q" #'kill-this-buffer)))
(gawmk/show-welcome-buffer)

(defun gawmk/keyboard-escape-quit ()
  "Like `keyboard-escape-quit', but never delete other windows.
Exit the minibuffer or a recursive edit, clear a prefix argument or
the region, call `buffer-quit-function', or bury a special buffer."
  (interactive)
  (cond ((eq last-command 'mode-exited) nil)
        ((> (minibuffer-depth) 0)
         (abort-recursive-edit))
        (current-prefix-arg
         nil)
        ((and transient-mark-mode mark-active)
         (deactivate-mark))
        ((> (recursion-depth) 0)
         (exit-recursive-edit))
        (buffer-quit-function
         (funcall buffer-quit-function))
        ((string-match "^ \\*" (buffer-name (current-buffer)))
         (bury-buffer))))
(general-def [remap keyboard-escape-quit] #'gawmk/keyboard-escape-quit)
(general-def :keymaps 'override "C-c" #'gawmk/keyboard-escape-quit)

;; Let a key be bound as a prefix even if it's already bound to a command
(general-auto-unbind-keys)

(general-create-definer gawmk/leader-key
  :states '(normal visual insert emacs)
  :keymaps 'override
  :prefix "SPC"
  :global-prefix "C-SPC")

(general-def :keymaps 'minibuffer-mode-map
  "C-j" #'previous-history-element
  "C-k" #'next-history-element)

(gawmk/leader-key
  "mc" '(compile :which-key "compile")
  "tt" '(ghostel-new :which-key "launch and rename ghostel")
  "ff" '(find-file :which-key "find file")
  "rf" '(consult-recent-file :which-key "open recent file")
  "hf" '(describe-function :which-key "describe function")
  "hb" '(describe-bindings :which-key "describe bindings")
  "hv" '(describe-variable :which-key "describe variable"))

(use-package evil
  :init
  (setq evil-want-integration t)
  (setq evil-want-keybinding nil)
  (setq evil-want-C-u-scroll t)
  (setq evil-want-C-i-jump nil)
  :config
  (evil-set-undo-system 'undo-redo)
  (evil-mode 1)

  (general-def :states 'motion
    "RET" nil
    ;; Use visual line motions even outside of visual-line-mode buffers
    "j" #'evil-next-visual-line
    "k" #'evil-previous-visual-line)
  (general-def :states 'insert
    "C-c" #'evil-normal-state
    "C-p" nil)                        ; for popper
  (general-def :states 'normal
    "C-p" nil                         ; for popper
    "C-v" #'evil-visual-line
    ;; FIXME: "S-v" is never generated by the keyboard (Shift-v is "V"),
    ;; so this binding is unreachable.
    "S-v" #'evil-visual-block
    "C-a" #'evil-append-line
    "L" #'evil-end-of-line
    "H" #'evil-beginning-of-line
    "&" #'async-shell-command)
  (general-def :states 'visual
    "C-/" #'comment-or-uncomment-region)

  (evil-set-initial-state 'messages-buffer-mode 'normal))

(use-package evil-collection
  :after evil
  :init
  ;; Its terminal ESC toggle defaults to C-c C-z in insert state too, which
  ;; turns C-c into a prefix in ghostel and shadows `ghostel-send-C-c'.
  (setq evil-collection-binding-overrides
        '((term-toggle-escape :state normal)))
  :config
  (evil-collection-init))

;; Free up C-w for `gawmk/window-map' (see Tab Bar and Window Management)
(general-def :states '(motion insert emacs) "C-w" nil)
(general-def "C-w" nil)

(use-package hydra)
(defhydra gawmk/hydra-text-scale (:timeout 3)
  "zoom"
  ("j" text-scale-increase "in")
  ("k" text-scale-decrease "out")
  ("d" nil "done" :exit t))

(defhydra gawmk/hydra-resize-windows (:timeout 3)
  "resize windows"
  ("l" evil-window-increase-width "increase width")
  ("h" evil-window-decrease-width "decrease width")
  ("k" evil-window-increase-height "increase height")
  ("j" evil-window-decrease-height "decrease height")
  ("d" nil "done" :exit t))

(gawmk/leader-key
  "ts" '(gawmk/hydra-text-scale/body :which-key "scale text")
  "rw" '(gawmk/hydra-resize-windows/body :which-key "resize windows"))

(gawmk/leader-key
  "st" '(tab-switch :which-key "switch tab")
  "kb" '(kill-buffer :which-key "kill buffer")
  "sb" '(consult-buffer :which-key "switch buffer"))

(use-package vertico
  :custom
  (vertico-scroll-margin 0)
  (vertico-resize t)
  (vertico-cycle t)
  :init
  (vertico-mode)
  :general
  (:keymaps 'vertico-map
   "C-k" #'vertico-previous
   "C-j" #'vertico-next))

;; Persist history over Emacs restarts. Vertico sorts by history position.
(use-package savehist
  :init
  (savehist-mode))

;; Emacs minibuffer configurations.
(use-package emacs
  :custom
  (context-menu-mode t)
  ;; Support opening new minibuffers from inside existing minibuffers.
  (enable-recursive-minibuffers t)
  ;; Hide commands in M-x which do not work in the current mode.
  (read-extended-command-predicate #'command-completion-default-include-p)
  ;; Do not allow the cursor in the minibuffer prompt
  (minibuffer-prompt-properties
   '(read-only t cursor-intangible t face minibuffer-prompt)))

(use-package orderless
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles partial-completion))))
  (completion-category-defaults nil)   ; Disable defaults, use our settings
  (completion-pcm-leading-wildcard t)) ; Emacs 31: partial-completion behaves like substring

(use-package marginalia
  :general
  (:keymaps 'minibuffer-local-map
   "M-A" #'marginalia-cycle)
  ;; Must be in :init so the mode is enabled right away (forces loading).
  :init
  (marginalia-mode))

(use-package consult
  :general ("C-s" #'consult-line)

  ;; Enable automatic preview at point in the *Completions* buffer.
  :hook (completion-list-mode . consult-preview-at-point-mode)

  :init
  ;; Nicer register preview for `consult-register-load',
  ;; `consult-register-store' and the built-in commands.
  (advice-add #'register-preview :override #'consult-register-window)
  (setq register-preview-delay 0.5)

  ;; Use Consult to select xref locations with preview
  (setq xref-show-xrefs-function #'consult-xref
        xref-show-definitions-function #'consult-xref)

  :config
  (consult-customize
   consult-theme :preview-key '(:debounce 0.2 any)
   consult-ripgrep consult-git-grep consult-grep consult-man
   consult-bookmark consult-recent-file consult-xref
   consult-source-bookmark consult-source-file-register
   consult-source-recent-file consult-source-project-recent-file
   :preview-key '(:debounce 0.4 any))

  (setq consult-narrow-key "<"))

(use-package project)

(gawmk/leader-key
  "pf" '(project-find-file :which-key "find a file in project")
  "pt" '(ghostel-project :which-key "launch a term in project root")
  "pc" '(project-compile :which-key "compile at project root")
  "ps" '(project-search :which-key "search regex in project")
  "pb" '(project-switch-to-buffer :which-key "switch to buffer in project")
  "pd" '(project-dired :which-key "switch to project root dired")
  "px" '(project-async-shell-command :which-key "async shell command in root")
  "pp" '(project-switch-project :which-key "switch project"))

(use-package tab-bar)
(tab-bar-mode 1)
(define-prefix-command 'gawmk/window-map)
(general-def :keymaps 'override "C-w" 'gawmk/window-map)

(setq tab-bar-new-tab-choice "*Welcome*")
(setq tab-bar-close-button-show nil
      tab-bar-new-button-show nil)

(general-def :keymaps 'gawmk/window-map
  ;; window navigation
  "h" #'evil-window-left
  "l" #'evil-window-right
  "j" #'evil-window-down
  "k" #'evil-window-up

  ;; splits
  "v" #'evil-window-vsplit
  "s" #'evil-window-split

  ;; misc
  "c" #'evil-window-delete
  "x" #'tab-bar-close-tab
  "=" #'balance-windows

  ;; swapping windows
  "H" #'evil-window-move-far-left
  "L" #'evil-window-move-far-right
  "J" #'evil-window-move-very-bottom
  "K" #'evil-window-move-very-top

  ;; tab bar
  "t"  #'tab-bar-new-tab
  "rn" #'tab-bar-rename-tab
  "rb" #'rename-buffer
  "n"  #'switch-to-next-buffer
  "p"  #'switch-to-prev-buffer)

(use-package popper
  :defer t
  :init
  ;; NOTE: C-M-p shadows org's `org-priority-down' binding.
  (general-def :keymaps 'override
    "C-p"   #'popper-toggle
    "M-p"   #'popper-cycle
    "C-M-p" #'popper-toggle-type
    "C-M-x" #'popper-kill-latest-popup)

  ;; Make sure mode maps don't shadow C-p
  (require 'comint)
  (general-def :states 'normal :keymaps '(shell-mode-map comint-mode-map)
    "C-p" nil)
  (general-def :keymaps 'comint-mode-map
    "C-p" nil)

  (setq popper-group-function #'popper-group-by-project) ; project.el projects

  (setq popper-reference-buffers
        '("\\*Messages\\*"
          "Output\\*$"
          "\\*Async Shell Command\\*"
          helpful-mode
          help-mode
          compilation-mode
          ;; eshell, shell, term and project ghostel buffers
          "^\\*eshell.*\\*$" eshell-mode
          "^\\*shell.*\\*$"  shell-mode
          "^\\*term.*\\*$"   term-mode
          "^\\*.+-ghostel\\*$")))

(popper-mode 1)
(popper-echo-mode 1)

(defun gawmk/popper-display-popup-right (buffer &optional alist)
  "Display popup-buffer BUFFER at the right side of the screen.
ALIST is an association list of action symbols and values.  See
Info node `(elisp) Buffer Display Action Alists' for details of
such alists."
  (display-buffer-in-side-window
   buffer
   (append alist
           `((window-height . ,popper-window-height)
             (side . right)
             (slot . 1)))))
(setq popper-display-control t)
(setq popper-display-function #'gawmk/popper-display-popup-right)

(use-package dired
  :ensure nil
  :custom ((dired-listing-switches "-aGho --group-directories-first"))
  :config
  (setq dired-kill-when-opening-new-dired-buffer t)
  (general-def :states 'normal :keymaps 'dired-mode-map
    "h" #'dired-up-directory
    "l" #'dired-find-file))

(use-package all-the-icons-dired
  :hook (dired-mode . all-the-icons-dired-mode))

(use-package dired-open
  :config
  (setq dired-open-extensions '(("mp4"  . "mpv")
                                ("mp3"  . "mpv")
                                ("mkv"  . "mpv")
                                ("opus" . "mpv")
                                ("docx" . "libreoffice")
                                ("xls"  . "libreoffice")
                                ("ods"  . "libreoffice")
                                ("xlsx" . "libreoffice"))))

(use-package dired-hide-dotfiles
  :hook (dired-mode . dired-hide-dotfiles-mode)
  :config
  (general-def :states 'normal :keymaps 'dired-mode-map
    "H" #'dired-hide-dotfiles-mode))

(gawmk/leader-key
  "dd" '(dired :which-key "open dired")
  "di" '(image-dired :which-key "view images in dired (thumbnails)")
  "dj" '(dired-jump :which-key "dired jump"))

(add-hook 'dired-mode-hook
          (lambda ()
            (text-scale-set 0)))

(use-package empv
  :config
  (setq empv-audio-dir "~/sync/multimedia/music/")
  (setq empv-fd-binary "fdfind")
  (setq empv-invidious-instance "https://yewtu.be/api/v1")
  (add-to-list 'empv-audio-file-extensions "opus"))

(gawmk/leader-key
  "mp" '(empv-hydra/body :which-key "empv stuff"))

(use-package denote
  :hook (dired-mode . denote-dired-mode)
  :config
  (setq denote-directory (expand-file-name "~/sync/org/notes/"))
  (setq denote-history-completion-in-prompts nil)

  ;; Rename Denote buffers to "[D] <title>" instead of their long file
  ;; name.  See `denote-rename-buffer-format'.
  (denote-rename-buffer-mode 1))

(use-package denote-org)

(gawmk/leader-key
  "dnr" '(denote-rename-file :which-key "rename a file to denote format")
  "dnl" '(denote-link-or-create :which-key "link a denote file")
  "dng" '(denote-grep :which-key "grep in denote notes")
  "dno" '(denote-open-or-create :which-key "open or create a note")
  "dnn" '(denote :which-key "create a denote"))

(use-package denote-explore)

;; temporary until karthink's org is upstream
(use-package org :load-path "~/.emacs.d/elpa/org-mode/lisp/"
  :config
  (setq org-startup-with-latex-preview t)
  (setq org-hide-leading-stars t)
  (setq org-startup-with-inline-images t)
  (setq org-image-actual-width nil)

  (general-def :keymaps 'org-mode-map
    "C-M-h" #'org-do-promote
    "C-M-l" #'org-do-demote
    "C-M-k" #'org-move-subtree-up
    "C-M-j" #'org-move-subtree-down
    ;; FIXME: shadowed by popper's C-M-p override (see Popper)
    "C-M-p" #'org-priority-down
    "C-M-S-p" #'org-priority-up
    "C-c" nil)

  (dolist (face '((org-level-1 . 1.5)
                  (org-level-2 . 1.3)
                  (org-level-3 . 1.2)
                  (org-level-4 . 1.1)
                  (org-level-5 . 1.1)
                  (org-level-6 . 1.1)
                  (org-level-7 . 1.1)
                  (org-level-8 . 1.1)))
    (set-face-attribute (car face) nil :weight 'bold :height (cdr face)))

  ;; visual stuff
  (setq org-ellipsis "▾")
  (setq org-hide-emphasis-markers t)
  (setq org-pretty-entities nil)

  ;; Follow the links
  (setq org-return-follows-link t)

  ;; log mode
  (setq org-agenda-start-with-log-mode t)
  (setq org-log-done 'time)
  (setq org-log-into-drawer t))

;; refile
(setq org-refile-targets '((org-agenda-files :maxlevel . 3))
      org-refile-use-outline-path 'file
      org-outline-path-complete-in-steps nil
      org-refile-allow-creating-parent-nodes 'confirm)

;; archive: .org_archive files are skipped by the agenda automatically
(setq org-archive-location "~/sync/org/archive.org_archive::* From %s")

;; Save Org buffers after refiling/archiving (agenda saves: see Org Agenda)
(dolist (fn '(org-refile org-archive-subtree))
  (advice-add fn :after (lambda (&rest _) (org-save-all-org-buffers))))

;; redisplay images after saving
(add-hook 'org-mode-hook
          (lambda ()
            (add-hook 'after-save-hook #'org-redisplay-inline-images nil 'make-it-local)))

(use-package org-download
  :config
  (setq org-download-heading-lvl nil)
  (setq org-download-method 'directory)
  (setq org-download-screenshot-method "flameshot gui -r > %s")
  (setq-default org-download-image-dir "./img"))

;; Drag-and-drop to `dired'
(add-hook 'dired-mode-hook 'org-download-enable)

(use-package org-tidy
  :hook
  (org-mode . org-tidy-mode)
  :config
  (setq org-tidy-protect-overlay nil))

(gawmk/leader-key
  "oa" '(org-agenda :which-key "org agenda")
  "oc" '(org-capture :which-key "org capture")
  "oss" '(org-download-screenshot :which-key "make an ss and paste it")
  "osp" '(org-download-clipboard :which-key "paste an ss from system clipboard")
  "oid" '(org-deadline :which-key "insert a deadline on a TODO")
  "oit" '(org-time-stamp :which-key "insert a timestamp on a TODO")
  "oil" '(org-insert-link :which-key "insert a link to a resource")
  "od" '(org-todo :which-key "cycle through TODO states")
  "ot" '(org-set-tags-command :which-key "insert a tag on a headline")
  "or" '(org-refile :which-key "move an org heading to a diff file")
  "oA" '(org-archive-subtree :which-key "archive heading to archive.org_archive")
  "ois" '(org-schedule :which-key "insert a scheduled tag on a TODO"))

(setq org-capture-templates
      `(("t" "Task" entry (file+headline "~/sync/org/inbox.org" "Tasks")
         ,(concat "* TODO [#B] %?\n"
                  "/Entered on/ %U"))

        ("n" "Note" entry (file+headline "~/sync/org/inbox.org" "Notes")
         "** %?")

        ("e" "Calendar" entry (file "~/sync/org/calendar.org")
         "* %?")

        ("j" "Work Log Entry"
         entry (file+datetree "~/sync/org/work-log.org")
         "* %?"
         :empty-lines 0)

        ("c" "Code To-Do"
         entry (file+headline "~/sync/org/inbox.org" "Code Related Tasks")
         "* TODO [#B] %?\n:Created: %T\n%i\n%a\nProposed Solution: ")

        ("m" "Meeting"
         entry (file+datetree "~/sync/org/meetings.org")
         "* %? :meeting:%^g \n:Created: %T\n** Attendees\n*** \n** Notes\n** Action Items\n*** TODO [#A] "
         :tree-type week
         :clock-in t
         :clock-resume t
         :empty-lines 0)))

;; TODO states
(setq org-todo-keywords
      '((sequence "TODO(t!)" "NEXT(n!)" "WAITING(w!)" "IN-PROGRESS(i!)" "|" "DONE(d!)" "CANC(c!)")))

;; auto insert mode when capturing
(add-hook 'org-capture-mode-hook 'evil-insert-state)
(add-hook 'org-mode-hook 'org-indent-mode)

;; TODO colors
(setq org-todo-keyword-faces
      '(("TODO"        . (:foreground "#d65d0e" :weight bold))
        ("WAITING"     . (:foreground "#d4679c" :weight bold))
        ("IN-PROGRESS" . (:foreground "#eebd35" :weight bold))
        ("DONE"        . (:foreground "#689d6a" :weight bold))))

(setq org-priority-faces
      '((?A . (:foreground "Grey"))
        (?B . (:foreground "Grey"))
        (?C . (:foreground "Grey"))))

;; DONE todo strikethrough
(defun gawmk/modify-org-done-face ()
  (setq org-fontify-done-headline t)
  (set-face-attribute 'org-done nil :strike-through t)
  (set-face-attribute 'org-headline-done nil
                      :strike-through t
                      :foreground "Grey"))

(with-eval-after-load 'org
  (gawmk/modify-org-done-face))

(add-hook 'org-mode-hook 'olivetti-mode)

;; agenda settings
(setq org-agenda-files '("~/sync/org"))
(setq org-agenda-restore-windows-after-quit t)
(setq org-agenda-window-setup 'only-window)

(setq org-agenda-skip-timestamp-if-done t)

;; olivetti mode for agenda
(add-hook 'org-agenda-mode-hook 'olivetti-mode)

;; save after any agenda action that changes things, plus on idle
(dolist (fn '(org-agenda-todo org-agenda-priority org-agenda-set-tags
                              org-agenda-schedule org-agenda-deadline org-agenda-refile
                              org-agenda-archive))
  (advice-add fn :after (lambda (&rest _) (org-save-all-org-buffers))))
(run-with-idle-timer 15 t #'org-save-all-org-buffers)
;; Agenda View "d"
(defun gawmk/org-skip-subtree-if-priority (priority)
  "Skip an agenda subtree if it has a priority of PRIORITY.

  PRIORITY may be one of the characters ?A, ?B, or ?C."
  (let ((subtree-end (save-excursion (org-end-of-subtree t)))
        (pri-value (* 1000 (- org-lowest-priority priority)))
        (pri-current (org-get-priority (thing-at-point 'line t))))
    (when (= pri-value pri-current)
      subtree-end)))

(setq org-agenda-skip-deadline-if-done t)

(setq org-agenda-custom-commands
      '(;; Daily Agenda & TODOs
        ("d" "Daily agenda and all TODOs"

         ;; Display items with priority A
         ((tags "PRIORITY=\"A\""
                ((org-agenda-skip-function '(org-agenda-skip-entry-if 'todo 'done))
                 (org-agenda-overriding-header "High-priority unfinished tasks:")))

          ;; View 7 days in the calendar view
          (agenda "" ((org-agenda-span 7)))

          ;; Display items with priority B (really it is view all items minus A & C)
          (alltodo ""
                   ((org-agenda-skip-function '(or (gawmk/org-skip-subtree-if-priority ?A)
                                                   (gawmk/org-skip-subtree-if-priority ?C)
                                                   (org-agenda-skip-if nil '(scheduled deadline))))
                    (org-agenda-overriding-header "ALL normal priority tasks:")))

          ;; Display items with priority C
          (tags "PRIORITY=\"C\""
                ((org-agenda-skip-function '(org-agenda-skip-entry-if 'todo 'done))
                 (org-agenda-overriding-header "Low-priority Unfinished tasks:"))))

         ;; Don't compress things
         ((org-agenda-compact-blocks nil)))))

;; agenda keybinds

(gawmk/leader-key
  "ou" '((lambda ()
           (interactive)
           (find-file (expand-file-name "~/sync/org/uni.org")))
         :which-key "open uni org file"))

(with-eval-after-load 'org-agenda
  (evil-set-initial-state 'org-agenda-mode 'normal)
  (general-def :states 'normal :keymaps 'org-agenda-mode-map
    "RET"   #'org-agenda-switch-to
    "M-RET" #'org-agenda-show
    "TAB"   #'org-agenda-goto

    "q"   #'org-agenda-quit
    "m"   #'org-tags-view
    "r"   #'org-agenda-refile
    "C-r" #'org-agenda-redo
    "S"   #'org-save-all-org-buffers
    "P"   #'org-agenda-priority-up
    ","   #'org-agenda-priority
    "p"   #'org-agenda-priority-down
    "d"   #'org-agenda-todo
    "t"   #'org-agenda-set-tags
    ";"   #'org-timer-set-timer
    "j"   #'org-agenda-next-line
    "k"   #'org-agenda-previous-line))

;; evil calendar
(defmacro gawmk/org-in-calendar (command)
  (let ((name (intern (format "gawmk/org-in-calendar-%s" command))))
    `(progn
       (defun ,name ()
         (interactive)
         (org-eval-in-calendar '(call-interactively #',command)))
       #',name)))

(general-def org-read-date-minibuffer-local-map
  "C-h" (gawmk/org-in-calendar calendar-backward-day)
  "C-l" (gawmk/org-in-calendar calendar-forward-day)
  "C-k" (gawmk/org-in-calendar calendar-backward-week)
  "C-j" (gawmk/org-in-calendar calendar-forward-week)
  "C-S-h" (gawmk/org-in-calendar calendar-backward-month)
  "C-S-l" (gawmk/org-in-calendar calendar-forward-month)
  "C-S-k" (gawmk/org-in-calendar calendar-backward-year)
  "C-S-j" (gawmk/org-in-calendar calendar-forward-year))

(use-package org-caldav
  :after org
  :config
  (setq org-caldav-url "http://192.168.1.69:5232/miki"
        org-caldav-calendar-id "6cdce643-20cd-4e68-3093-c8f5dd2306a4"
        org-caldav-days-in-past 90
        org-icalendar-timezone "Europe/Warsaw"
        org-caldav-sync-direction 'cal->org
        org-caldav-files nil
        org-caldav-inbox "~/sync/org/calendar.org"))

(setq org-babel-python-command "python3")
(add-hook 'org-babel-after-execute-hook 'org-redisplay-inline-images)
(setq org-confirm-babel-evaluate nil)
(org-babel-do-load-languages
 'org-babel-load-languages
 '((emacs-lisp . t)
   (python . t)
   (C . t)
   (lisp . t)))

;; Common Lisp blocks run in the live SBCL image through SLY (see Lisp),
;; not SLIME.  Needs a connection: start one with M-x sly first.
(setq org-babel-lisp-eval-fn #'sly-eval)

(require 'org-tempo)
(add-to-list 'org-structure-template-alist '("el" . "src emacs-lisp"))
(add-to-list 'org-structure-template-alist '("li" . "src lisp"))
(add-to-list 'org-structure-template-alist '("py" . "src python"))

;; tangle on save
(defun gawmk/org-babel-tangle-config ()
  (when (string-equal (buffer-file-name)
                      (expand-file-name "~/dotfiles/.emacs.d/config.org"))
    ;; Dynamic scoping to the rescue
    (let ((org-confirm-babel-evaluate nil))
      (org-babel-tangle))))

(gawmk/leader-key
  "xb" '(org-babel-execute-src-block :which-key "execute a code block")
  "xa" '(async-shell-command :which-key "execute a shell command asynchronously"))

(add-hook 'org-mode-hook
          (lambda ()
            (add-hook 'after-save-hook #'gawmk/org-babel-tangle-config nil 'make-it-local)))

(defun gawmk/org-babel-edit ()
  "Edit src block with LSP support.
Tangle the block, then set the `org-edit-special' buffer's
`buffer-file-name' to the tangled file's absolute path and start eglot."
  (interactive)
  ;; `org-babel-get-src-block-info' returns lang, code and header params;
  ;; the :tangle param of the latter gives the file name.
  (let ((tangled-file-name
         (expand-file-name (assoc-default :tangle (nth 2 (org-babel-get-src-block-info))))))
    ;; tangle the src block at point
    (org-babel-tangle '(4))
    (org-edit-special)
    ;; Now we're in the special edit buffer. Point `buffer-file-name' at
    ;; the tangled file so the language server sees an actual file.
    (setq-local buffer-file-name tangled-file-name)
    (eglot-ensure)))

(gawmk/leader-key
  "oe" '(gawmk/org-babel-edit :which-key "edit a source code block with lsp support"))
(general-def :states 'normal :keymaps 'org-src-mode-map
  "ZZ" #'org-edit-src-exit
  "ZQ" #'org-edit-src-abort)

(use-package org-present
  :hook ((org-present-mode . gawmk/org-present-start)
         (org-present-mode-quit . gawmk/org-present-end))
  :config
  (defvar gawmk/org-present-blink-was-on nil
    "Whether `blink-cursor-mode' was on before the presentation started.")

  (defun gawmk/org-present-update-header ()
    "Set the top padding: X lines at org-present's zoom, smaller when
zoomed in further (and bigger when zoomed out)."
    (let ((zoom (expt text-scale-mode-step
                      (- text-scale-mode-amount org-present-text-scale))))
      (setq-local header-line-format
                  (propertize " " 'face `(:height ,(max 0.3 (/ 1.5 zoom))
                                          :inherit default)))
      (force-mode-line-update)))

  (defun gawmk/org-present-start ()
    (setq-local face-remapping-alist
                `((default (:height 0.8) variable-pitch)
                  (org-block (:height 1.0) fixed-pitch org-block)
                  (org-code fixed-pitch)
                  ;; #+TITLE / #+AUTHOR values: bigger, in theme colors
                  (org-document-title (:height 2.0 :weight bold
                                       :foreground ,(doom-color 'yellow))
                                      org-document-title)
                  (org-document-info (:height 1.3
                                      :foreground ,(doom-color 'blue))
                                     org-document-info)
                  ;; The "#+TITLE:" / "#+AUTHOR:" labels themselves: dim
                  (org-document-info-keyword (:height 0.8) shadow)
                  ;; Draw the spacer header line with the normal
                  ;; (transparent) background, not the theme's own color
                  (header-line default)))
    (setq-local org-hide-emphasis-markers t)
    (org-display-inline-images)
    (org-present-big)
    (olivetti-mode 1)
    (olivetti-set-width 0.6)
    ;; Empty header line as top padding, shrinking as the text grows
    (gawmk/org-present-update-header)
    (add-hook 'text-scale-mode-hook #'gawmk/org-present-update-header nil t)
    ;; No blinking cursor while presenting (global mode, restored on quit)
    (setq gawmk/org-present-blink-was-on blink-cursor-mode)
    (blink-cursor-mode -1)
    ;; org-present turns its keymap on by setting a variable, which
    ;; evil doesn't notice; refresh so evil-collection's J/K/q work
    ;; right away instead of only after ESC.
    (evil-normal-state)
    (evil-normalize-keymaps))
  (defun gawmk/org-present-end ()
    (setq-local face-remapping-alist nil)
    (remove-hook 'text-scale-mode-hook #'gawmk/org-present-update-header t)
    (kill-local-variable 'header-line-format)
    (when gawmk/org-present-blink-was-on
      (blink-cursor-mode 1))
    (org-present-small)
    (org-remove-inline-images)
    (kill-local-variable 'olivetti-body-width)
    (olivetti-mode -1)
    (olivetti-mode 1))
  (add-hook 'org-present-after-navigate-functions
            (lambda (_buf _heading) (org-show-subtree))))

(use-package ghostel
  :init
  ;; Keep C-w (`gawmk/window-map') and C-p (popper) out of the terminal.
  ;; Set before ghostel loads: the semi-char keymap is built from this list.
  (setq ghostel-keymap-exceptions
        '("C-c" "C-x" "C-u" "C-h" "M-x" "M-:" "C-\\" "C-w" "C-p"))
  :config
  (setq ghostel-timer-delay 0.01)
  (setq ghostel-max-scrollback (* 64 1024 1024)) ; bytes, not lines
  (general-def :states 'insert :keymaps 'ghostel-mode-map
    "C-c" #'ghostel-send-C-c))

(defun gawmk/launch-ghostel (buffer-name)
  "Start a terminal and rename buffer."
  (interactive "sbuffer name: ")
  (ghostel)
  (rename-buffer buffer-name t))

;; Also makes `ghostel-mode' start in insert state (`evil-ghostel-initial-state').
(use-package evil-ghostel
  :after (evil ghostel)
  :hook (ghostel-mode . evil-ghostel-mode)
  :config
  ;; evil-ghostel passes C-p/C-w to the shell in insert state, and evil's
  ;; keymaps take precedence over the `override' map, so unbind them here.
  (general-def :states 'insert :keymaps 'evil-ghostel-mode-map
    "C-p" nil
    "C-w" nil))

(use-package magit)
(setq magit-display-buffer-function #'magit-display-buffer-same-window-except-diff-v1)
(gawmk/leader-key
  "mg" '(magit-status :which-key "magit status pane")
  "cmg" '(magit-clone :which-key "clone a repository"))

(use-package markdown-mode
  :mode (("README\\.md\\'" . gfm-mode)      ; GitHub flavor for READMEs
         ("\\.md\\'"       . markdown-mode)
         ("\\.markdown\\'" . markdown-mode))
  :custom
  ;; links
  (markdown-hide-urls t)                    ; [text](…) collapses the URL
  (markdown-url-compose-char "∞")
  ;; rendering
  (markdown-fontify-code-blocks-natively t) ; syntax-highlight fenced blocks
  (markdown-enable-math t)
  (markdown-asymmetric-header t)            ; ## Foo, not ## Foo ##
  (markdown-nested-imenu-heading-index t)
  ;; images
  (markdown-max-image-size '(800 . nil))    ; scale down wide images
  (markdown-display-remote-images nil)      ; t = fetches over network on open
  :hook (markdown-mode . gawmk/markdown-setup))

(defun gawmk/markdown-refresh-images ()
  "Redisplay inline images, avoiding duplicate overlays."
  (when (display-graphic-p)
    (markdown-remove-inline-images)
    (markdown-display-inline-images)))

(defun gawmk/markdown-setup ()
  (gawmk/markdown-refresh-images)
  (add-hook 'after-save-hook #'gawmk/markdown-refresh-images nil t))

(use-package pandoc-mode)

;; FIXME: "pa" can't be both a command and a prefix ("pac"/"paa");
;; `general-auto-unbind-keys' drops the "pa" binding.
(gawmk/leader-key
  "ep" '(pandoc-main-hydra/body :which-key "pandoc export dispatcher")
  "pa" '(pdf-annot-add-markup-annotation :which-key "add pdf annotation")
  "pac" '(pdf-annot-edit-contents-commit :which-key "")
  "paa" '(pdf-annot-edit-contents-abort :which-key "")
  "eo" '(org-export-dispatch :which-key "org export dispatcher"))

(use-package pdf-tools
  :defer t
  :commands (pdf-loader-install)
  :general
  (:keymaps 'pdf-view-mode-map
   "C-S-j" #'pdf-view-goto-page)
  :init (pdf-loader-install)
  :config (add-to-list 'revert-without-query "\\.pdf\\'"))

;; No line numbers or cursor in PDF buffers. These are buffer-local on
;; purpose: `blink-cursor-mode' and `line-number-mode' are global modes.
(add-hook 'pdf-view-mode-hook
          (lambda ()
            (display-line-numbers-mode -1)
            (setq-local evil-normal-state-cursor (list nil))
            (setq-local line-number-mode nil)))

(use-package csv-mode)
(add-hook 'csv-mode-hook #'csv-align-mode)

(add-hook 'js-json-mode-hook #'json-pretty-print-buffer)

(use-package eglot
  :config
  (fset #'jsonrpc--log-event #'ignore)
  (setq eldoc-echo-area-use-multiline-p nil)
  (setq eglot-connect-timeout 1000)
  (add-hook 'c-mode-hook #'eglot-ensure)
  (add-hook 'python-mode-hook #'eglot-ensure))

(with-eval-after-load 'eglot
  (setq completion-category-defaults nil)
  ;; C uses eglot's default (clangd, then ccls) -- neither is installed yet.
  (add-to-list 'eglot-server-programs
               '((python-mode python-ts-mode)
               . ("basedpyright-langserver" "--stdio"))))

  ;; (use-package eglot-booster
  ;;   :after eglot
  ;;   :config (eglot-booster-mode))

  (use-package eldoc
    :defer
    :custom
    (eldoc-idle-delay 0.1)
    :config
    (with-eval-after-load 'evil-collection-eglot
      (general-def :states 'normal :keymaps 'eglot-mode-map
  	"K" #'eldoc))
    ;; Jump into the *eldoc* window after opening it
    (advice-add 'eldoc-doc-buffer :after
  		(lambda (&rest _)
                  (let ((buf (get-buffer "*eldoc*")))
                    (when (buffer-live-p buf)
                      (select-window (get-buffer-window buf))))))

    (add-hook 'eglot-managed-mode-hook (lambda () (eldoc-mode -1))))

  (use-package markdown-mode)

(use-package devdocs)

(use-package corfu
  :init
  (global-corfu-mode)

  :custom
  (corfu-cycle t)
  (corfu-auto t)
  (corfu-auto-prefix 2)
  (corfu-auto-delay 0.0)
  (corfu-echo-documentation 0.25)

  :general
  (:keymaps 'corfu-map
   "RET" nil
   "C-j" #'corfu-next
   "C-k" #'corfu-previous
   "C-<return>" #'corfu-insert))

(use-package cape
  :init
  (add-hook 'completion-at-point-functions #'cape-file)
  (add-hook 'completion-at-point-functions #'cape-tex)
  (add-hook 'completion-at-point-functions #'cape-elisp-block))

(setq text-mode-ispell-word-completion nil)

(use-package ledger-mode
  :custom
  ((ledger-binary-path "hledger")
   (ledger-mode-should-check-version nil)
   (ledger-report-auto-width nil)
   (ledger-report-links-in-register nil)
   (ledger-report-native-highlighting-arguments '("--color=always")))
  :mode ("\\.hledger\\'" "\\.ledger\\'"))

;; NOTE: this overrides the `ledger-binary-path' set in :custom above
(setq ledger-binary-path "hledger.sh")
(setq ledger-default-date-string "%Y-%m-%d")

(setq ledger-reports
      '(("net" "%(binary) bs not:equity not:investments")
        ("budget" "%(binary) bal --budget -p thismonth -X CHF --tree expenses --infer-market-prices")
        ("bal" "%(binary) bal")))

(gawmk/leader-key
  "la" '(ledger-add-transaction :which-key "add a ledger transaction")
  "le" '(ledger-report-edit-report :which-key "edit a running report")
  "ll" '((lambda ()
           (interactive)
           (find-file (expand-file-name "~/sync/docs/finance/ledger.ledger")))
         :which-key "open ledger")
  "lr" '(ledger-report :which-key "generate a ledger report"))

(use-package auctex
  :config
  (setq TeX-parse-self t)             ; Enable parse on load.
  (setq TeX-auto-save t)              ; Enable parse on save.
  (setq-default TeX-master nil)

  (gawmk/leader-key
    "lc" '(TeX-command-run-all :which-key "compile and preview"))

  (setq TeX-PDF-mode t)               ; PDF mode (rather than DVI-mode)

  ;; Highlight misspelled words in TeX buffers and in elisp comments/strings
  (add-hook 'TeX-mode-hook 'flyspell-mode)
  (add-hook 'emacs-lisp-mode-hook 'flyspell-prog-mode)
  ;; Default dictionary. To change do M-x ispell-change-dictionary RET.
  (setq ispell-dictionary "english")
  (add-hook 'TeX-mode-hook
            (lambda () (TeX-fold-mode 1)))
  (setq TeX-view-program-selection '((output-pdf "PDF Tools"))
        TeX-source-correlate-start-server t)
  (setq LaTeX-babel-hyphen nil))      ; Disable language-specific hyphen insertion.

(use-package latex
  :ensure auctex
  :hook ((LaTeX-mode . prettify-symbols-mode)))

(use-package cdlatex
  :hook ((LaTeX-mode . turn-on-cdlatex)
         (org-mode . org-cdlatex-mode))
  :general
  (:keymaps 'cdlatex-mode-map
   "<tab>" #'cdlatex-tab))
(require 'cdlatex)
(add-to-list 'cdlatex-command-alist
             '("vb" "bmatrix environment" "\\begin{bmatrix} \n ? \n\\end{bmatrix}" cdlatex-position-cursor nil nil t))
(add-to-list 'cdlatex-command-alist
             '("pr" "partial symbol" "\\partial ?" cdlatex-position-cursor nil nil t))

(use-package yasnippet
  :hook ((LaTeX-mode . yas-minor-mode)
         (org-mode . yas-minor-mode)
         (post-self-insert . gawmk/yas-try-expanding-auto-snippets))
  :config
  (use-package warnings
    :config
    (cl-pushnew '(yasnippet backquote-change)
                warning-suppress-types
                :test 'equal))

  (setq yas-triggers-in-field t)

  ;; Function that tries to autoexpand YaSnippets
  ;; The double quoting is NOT a typo!
  (defun gawmk/yas-try-expanding-auto-snippets ()
    (when (and (boundp 'yas-minor-mode) yas-minor-mode)
      (let ((yas-buffer-local-condition ''(require-snippet-condition . auto)))
        (yas-expand)))))

;; CDLatex integration with YaSnippet: Allow cdlatex tab to work inside Yas
;; fields
(use-package cdlatex
  :hook ((cdlatex-tab . yas-expand)
         (cdlatex-tab . gawmk/cdlatex-in-yas-field))
  :config
  (use-package yasnippet
    :general
    (:keymaps 'yas-keymap
     "<tab>" #'gawmk/yas-next-field-or-cdlatex
     "TAB"   #'gawmk/yas-next-field-or-cdlatex)
    :config
    (defun gawmk/cdlatex-in-yas-field ()
      ;; Check if we're at the end of the Yas field
      (when-let* ((_ (overlayp yas--active-field-overlay))
                  (end (overlay-end yas--active-field-overlay)))
        (if (>= (point) end)
            ;; Call yas-next-field if cdlatex can't expand here
            (let ((s (thing-at-point 'sexp)))
              (unless (and s (assoc (substring-no-properties s)
                                    cdlatex-command-alist-comb))
                (yas-next-field-or-maybe-expand)
                t))
          ;; otherwise expand and jump to the correct location
          (let (cdlatex-tab-hook minp)
            (setq minp
                  (min (save-excursion (cdlatex-tab)
                                       (point))
                       (overlay-end yas--active-field-overlay)))
            (goto-char minp) t))))

    (defun gawmk/yas-next-field-or-cdlatex ()
      "Jump to the next Yas field correctly with cdlatex active."
      (interactive)
      (if (or (bound-and-true-p cdlatex-mode)
              (bound-and-true-p org-cdlatex-mode))
          (cdlatex-tab)
        (yas-next-field-or-maybe-expand)))))

(use-package gptel
  :config
  (setq gptel-default-mode 'org-mode)
  (gawmk/leader-key
    "gps" '(gptel-send :which-key "Send text up to point to gptel")
    "gpm" '(gptel-menu :which-key "Open the gptel menu")
    "gpt" '(gptel :which-key "Open a dedicated gptel buffer"))

  (setq
   gptel-model 'gemma3:4b
   gptel-backend (gptel-make-ollama "Ollama"
                   :host "localhost:11434"
                   :stream t
                   :models '(gemma3:4b))))

(use-package julia-mode)
(use-package eglot-jl)

(use-package jupyter)
(setq org-babel-default-header-args:jupyter-python '((:async . "yes")
                                                     (:session . "jl")
                                                     (:results . "raw")
                                                     (:kernel . "python3")))

(use-package ein)

(defun gawmk/python-noindent-docstring (&optional _previous)
  (if (eq (car (python-indent-context)) :inside-docstring)
      'noindent))
(advice-add 'python-indent-line :before-until #'gawmk/python-noindent-docstring)

;; Lisp IDE: connects Emacs to a live SBCL image
(use-package sly
  :ensure t
  :custom (inferior-lisp-program "sbcl"))

;; Structural editing + readable parens (source buffers only;
;; paredit in the SLY REPL can interfere with RET)
(use-package paredit
  :ensure t
  :hook (lisp-mode . paredit-mode))
(use-package rainbow-delimiters
  :ensure t
  :hook ((lisp-mode sly-mrepl-mode) . rainbow-delimiters-mode))

;; Shows the keys you press, so the room can follow C-c C-c etc.
(use-package keycast :ensure t)

;; Keep eglot out of Lisp buffers if you auto-start it elsewhere
(add-hook 'prog-mode-hook
          (lambda ()
            (unless (derived-mode-p 'lisp-mode 'emacs-lisp-mode)
              (eglot-ensure))))

(dolist (hook '(lisp-mode-hook emacs-lisp-mode-hook))
(add-hook hook (lambda () (setq indent-tabs-mode nil))))
