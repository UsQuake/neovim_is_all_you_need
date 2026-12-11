-- PEP 8 기본 들여쓰기
vim.opt_local.tabstop = 4
vim.opt_local.shiftwidth = 4
vim.opt_local.expandtab = true

-- 내장 Omni-complete (<C-x><C-o>)
vim.opt_local.omnifunc = 'python3complete#Complete'

-- 현재 파일 실행 (<leader>r)
vim.keymap.set('n', '<leader>r', ':split | terminal python3 %<CR>', {
  buffer = true,
  desc = 'Run Python file',
})

-- 표준 라이브러리 pdb 디버거 진입 (<leader>d)
-- 코드 내 중단점 위치에는 내장 함수 breakpoint() 사용
vim.keymap.set('n', '<leader>d', ':split | terminal python3 -m pdb %<CR>', {
  buffer = true,
  desc = 'Debug Python with pdb',
})
