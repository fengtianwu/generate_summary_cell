;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;
;; Filename: generate_summary_cell.lisp
;;
;; Description:
;;   This script provides functions to create a summary layout cell named "ALL_CELLS"
;;   in a given library. It populates this cell with instances of other specified
;;   cells from the same library, arranged in a single row.
;;
;; Author: Gemini
;;
;; Cadence Version: 6.1.6
;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;;
;;; Function: select_qualifying_cells
;;;
;;; Selects cell names from a library based on a specific criterion:
;;; a cell is selected if another cell with the same name appended with "c"
;;; also exists in the library. This function is purely functional and does
;;; not modify any data.
;;;
;;; Parameters:
;;;   lib_name - The name of the library (string).
;;;
;;; Returns:
;;;   A list of qualifying cell names (list of strings), or nil if the
;;;   library is not found or no qualifying cells exist.
;;;
(defun select_qualifying_cells (lib_name)
  (let (lib all_cell_names qualifying_cells)
    (setq lib (ddGetObj lib_name))
    (setq all_cell_names (and lib (mapcar (lambda (c) (dbGetq c "name")) (dbGetq lib "cells"))))
    (setq qualifying_cells nil)
    (when all_cell_names
      (foreach cell_name all_cell_names
        (when (member (strcat cell_name "c") all_cell_names)
          (setq qualifying_cells (cons cell_name qualifying_cells))))
      (reverse qualifying_cells))))

;;;
;;; Function: create_summary_cell
;;;
;;; Creates or overwrites a layout cell named "ALL_CELLS" and instantiates
;;; the cells from the provided list. The instances are placed in a row
;;; along the x-axis.
;;;
;;; Parameters:
;;;   lib_name      - The name of the library (string).
;;;   cell_name_list - A list of cell names to instantiate (list of strings).
;;;
;;; Returns:
;;;   t if successful, nil otherwise.
;;;
(defun create_summary_cell (lib_name cell_name_list)
  (let (target_cv summary_cell_name view_name x_placement spacing)
    (setq summary_cell_name "ALL_CELLS")
    (setq view_name "layout")
    (setq x_placement 0.0)
    (setq spacing 10.0)
    
    (when (and (ddGetObj lib_name) cell_name_list)
      (setq target_cv (dbOpenCellViewByType lib_name summary_cell_name view_name "maskLayout" "a"))
      (when target_cv
        (foreach shape (dbGetq target_cv "shapes") (dbDeleteObject shape))
        (foreach instance (dbGetq target_cv "instances") (dbDeleteObject instance))

        (mapc
          (lambda (cell_name)
            (let (master_cv inst_name)
              (setq master_cv (dbOpenCellViewByType lib_name cell_name view_name))
              (setq inst_name (symbolToString (gensym "I")))
              (when master_cv
                (let (inst_bbox inst_width origin)
                  (setq inst_bbox (dbGetq master_cv "bBox"))
                  (setq inst_width (difference (car (cadr inst_bbox)) (car (car inst_bbox))))
                  (setq origin (list x_placement 0.0))
                  (dbCreateInst target_cv master_cv inst_name origin "R0")
                  (setq x_placement (plus x_placement inst_width spacing))
                  (dbClose master_cv)
                )
              )
            )
          )
          cell_name_list
        )

        (dbSave target_cv)
        (dbClose target_cv)
        t
      )
    )
  )
)

;;;
;;; Top-level function to execute the full process.
;;; This function orchestrates the selection of cells and the creation
;;; of the summary cell.
;;;
;;; Example Usage in CIW:
;;;   (load "generate_summary_cell.lisp")
;;;   (generate_all_cells_in_lib "my_library_name")
;;;
(defun generate_all_cells_in_lib (lib_name)
  (let ((qualifying_cells (select_qualifying_cells lib_name)))
    (if qualifying_cells
        (progn
          (printf "Found %d qualifying cells in library %s.\n" (length qualifying_cells) lib_name)
          (create_summary_cell lib_name qualifying_cells)
          (printf "Successfully created or updated '%s' cell in library %s.\n" "ALL_CELLS" lib_name))
        (printf "No qualifying cells found in library %s.\n" lib_name))))