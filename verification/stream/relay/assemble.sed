# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# Assembly only. Retain the existing OSC1IR lowering and join template.
s/^fn renderJoin to void$/fn renderJoin wide bool to void/
/^  say joinPart4$/,/^  say joinPart8$/c\
  pwHead wide
/^  say joinPart18$/,/^  number sub sub ulong 1048576 128 len br_label$/c\
  pwLimit wide
/^  if eq mode 74$/i\
  if and ge mode 97 le mode 120\
    rcWrite mode\
    ret 0\
  end
s/^  if eq mode 74$/  if or eq mode 74 eq mode 87/
s/^    renderJoin$/    renderJoin eq mode 87/
s/^  say joinPart22$/  pjPay/
/^  say joinPart12$/a\
  say pjEq
s/^  say joinPart24$/  pjCmp/
/^  say stage0$/,/^  say stage14$/c\
  rrEmit
/^  say joinPart16$/a\
  pwPort
s/^  say joinPart26$/  pwPrefix/
