vim9script

import autoload '../autoload/DvD/DvD.vim' as Script 

command! -nargs=? Patate Script.CreatePatate(empty(<q-args>) ? 1 : str2nr(<q-args>))
command! -nargs=? DvD Script.CreateDvD(empty(<q-args>) ? 1 : str2nr(<q-args>))
command! -nargs=0 DvDStop Script.Stop()
