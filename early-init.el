;;; early-init.el --- generated from README.org  -*- lexical-binding: t; -*-

(defvar file-name-handler-alist-old file-name-handler-alist)
(setq file-name-handler-alist nil
      message-log-max 16384
      gc-cons-threshold 402653184
      gc-cons-percentage 0.6)
(add-hook 'after-init-hook
          (lambda ()
            (setq file-name-handler-alist file-name-handler-alist-old
                  gc-cons-threshold 16777216
                  gc-cons-percentage 0.1)
            (garbage-collect)))

(setq-default inhibit-redisplay t
              inhibit-message t)
(add-hook 'window-setup-hook
          (lambda ()
            (setq-default inhibit-redisplay nil
                          inhibit-message nil)
            (redisplay)))

(setq native-comp-async-report-warnings-errors 'silent)

(setq inhibit-startup-screen t)
(fset 'display-startup-echo-area-message #'ignore)
(fset 'display-startup-screen #'ignore)

(scroll-bar-mode -1)
(tool-bar-mode -1)

(setq default-frame-alist
      '((font . "JetBrains Mono-15:weight=light")
        (cursor-type . box)
        (vertical-scroll-bars . nil)
        (alpha 100)                     ; opaque frame
        (height . 70)
        (width . 200)
        (left . +25)
        (top . +50)
        (ns-transparent-titlebar . t)
        (ns-appearance . dark)
        (alpha-background . 95)))       ; slightly transparent background
(setq frame-title-format ""         ; empty title bar
      ns-use-proxy-icon nil)              ; no file icon in it
;; frame sizes in pixels, not whole characters: macOS tiling fits exactly;
;; font or padding changes keep the frame size
(setq frame-resize-pixelwise t
      frame-inhibit-implied-resize t)

(provide 'early-init)
;;; early-init.el ends here
