; RUN: not llvm-spirv %s --spirv-igca-target=igca_20c --spirv-igca-target=igca_60 -o %t.spv 2>&1 | FileCheck %s

; --spirv-igca-target may only be given once; otherwise which value wins
; depends silently on command-line order.
;
; LLVM 14's cl::opt rejects a repeated non-list option itself, before our
; own getNumOccurrences() check ever runs, with this generic message.

; CHECK: for the --spirv-igca-target option: may only occur zero or one times!

target triple = "spir64-unknown-unknown"

define spir_kernel void @foo() {
  ret void
}
