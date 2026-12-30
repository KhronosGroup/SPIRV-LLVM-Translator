; Check that inline assembly calls are translated back as convergent. SPIR-V
; cannot express it, and without it a pass such as jump threading may copy a
; barrier in the assembly into divergent control flow.

; RUN: llvm-as %s -o %t.bc
; RUN: llvm-spirv -spirv-ext=+SPV_INTEL_inline_assembly %t.bc -o %t.spv
; RUN: llvm-spirv -r %t.spv -o %t.rev.bc
; RUN: llvm-dis < %t.rev.bc | FileCheck %s --check-prefix=CHECK-LLVM

; CHECK-LLVM: call void asm sideeffect "barrier", ""() #[[#ATTR:]]
; CHECK-LLVM: attributes #[[#ATTR]] = { convergent

target datalayout = "e-i64:64-v16:16-v24:32-v32:32-v48:64-v96:128-v192:256-v256:256-v512:512-v1024:1024-n8:16:32:64"
target triple = "spir64-unknown-unknown"

define spir_kernel void @foo(i32 %x, ptr addrspace(1) %p) {
entry:
  %c = icmp eq i32 %x, 0
  br i1 %c, label %if.then, label %if.end

if.then:
  store i32 1, ptr addrspace(1) %p, align 4
  br label %if.end

if.end:
  call void asm sideeffect "barrier", ""() #0
  ret void
}

attributes #0 = { convergent nounwind }
