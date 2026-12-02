; RUN: not llvm-spirv %s --spirv-igca-target=igca_20x -o %t.spv 2>&1 | FileCheck %s
; RUN: not llvm-spirv %s --spirv-igca-target=100c -o %t.spv 2>&1 | FileCheck %s
; RUN: not llvm-spirv %s --spirv-igca-target=igca_20a -o %t.spv 2>&1 | FileCheck %s

; --spirv-igca-target must name an IGCA target, igca_<N>[c|r][a].
; "a" ("exact") is only valid after "c" or "r" -- bare "a" alone is
; specifically undefined by the spec, and is not a real IGCA spelling
; either way.

; CHECK: InvalidIGCATarget: Expects igca_<N>[c|r][a] IGCA target:

target triple = "spir64-unknown-unknown"

define spir_kernel void @foo() {
  ret void
}
