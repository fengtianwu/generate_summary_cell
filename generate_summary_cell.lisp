;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;
;; Filename: generate_summary_cell.lisp
;;
;; Description:
;;   This script provides functions to create a summary layout cell named "ALL_CELLS"
;;   in a given library. It populates this cell with instances of other specified
;;   cells from the same library, arranged in a compact matrix format.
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
;;; the cells from the provided list. The instances are placed in a matrix
;;; arrangement.
;;;
;;; Parameters:
;;;   lib_name      - The name of the library (string).
;;;   cell_name_list - A list of cell names to instantiate (list of strings).
;;;
;;; Returns:
;;;   t if successful, nil otherwise.
;;;
(defun create_summary_cell (lib_name cell_name_list)
  (let (target_cv summary_cell_name view_name spacing max_width max_height num_cells num_cols current_col current_row)
    (setq summary_cell_name "ALL_CELLS")
    (setq view_name "layout")
    (setq spacing 10.0)
    (setq max_width 0.0)
    (setq max_height 0.0)

    ;; Step 1: Find the maximum width and height among all cells.
    (foreach cell_name cell_name_list
      (let (master_cv bBox width height)
        (setq master_cv (dbOpenCellViewByType lib_name cell_name view_name))
        (when master_cv
          (setq bBox (dbGetq master_cv "bBox"))
          (setq width (difference (car (cadr bBox)) (car (car bBox))))
          (setq height (difference (cadr (cadr bBox)) (cadr (car bBox))))
          (when (greaterp width max_width) (setq max_width width))
          (when (greaterp height max_height) (setq max_height height))
          (dbClose master_cv))))

    ;; Step 2: Calculate grid dimensions to be as square as possible.
    (setq num_cells (length cell_name_list))
    (setq num_cols (ceiling (sqrt num_cells)))
    (setq current_col 0)
    (setq current_row 0)

    ;; Proceed only if the library exists and there are cells to place.
    (when (and (ddGetObj lib_name) cell_name_list)
      (setq target_cv (dbOpenCellViewByType lib_name summary_cell_name view_name "maskLayout" "a"))
      (when target_cv
        (foreach shape (dbGetq target_cv "shapes") (dbDeleteObject shape))
        (foreach instance (dbGetq target_cv "instances") (dbDeleteObject instance))

        ;; Step 3: Place instances in a grid.
        (foreach cell_name cell_name_list
          (let (master_cv inst_name x_placement y_placement origin)
            (setq master_cv (dbOpenCellViewByType lib_name cell_name view_name))
            (setq inst_name (symbolToString (gensym "I")))
            
            (when master_cv
              (setq x_placement (times current_col (plus max_width spacing)))
              (setq y_placement (times current_row (plus max_height spacing)))
              (setq origin (list x_placement y_placement))
              
              (dbCreateInst target_cv master_cv inst_name origin "R0")
              (dbClose master_cv)

              ;; Update column and row counters for the next placement.
              (setq current_col (plus current_col 1))
              (when (equal current_col num_cols)
                (setq current_col 0)
                (setq current_row (plus current_row 1))))))

        (dbSave target_cv)
        (dbClose target_cv)
        t))))

;;;
;;; Top-level function to execute the full process.
;;;
(defun generate_all_cells_in_lib (lib_name)
  (let ((qualifying_cells (select_qualifying_cells lib_name)))
    (if qualifying_cells
        (progn
          (printf "Found %d qualifying cells in library %s.\n" (length qualifying_cells) lib_name)
          (create_summary_cell lib_name qualifying_cells)
          (printf "Successfully created or updated '%s' cell in library %s.\n" "ALL_CELLS" lib_name))
        (printf "No qualifying cells found in library %s.\n" lib_name))))
