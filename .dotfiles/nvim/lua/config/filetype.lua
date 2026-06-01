-- File type configuration
-- This file contains custom filetype associations

vim.filetype.add({
  pattern = {
    -- Match exact filename constants.def as Fortran
    ["constants.def"] = "fortran",
  },
})