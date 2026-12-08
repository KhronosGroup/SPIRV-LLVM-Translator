; A bf16 math intrinsic that is the first bf16 arithmetic in the module must
; declare BFloat16ArithmeticEXT itself.

; RUN: llvm-as %s -o %t.bc
; RUN: llvm-spirv %t.bc --spirv-ext=+SPV_KHR_bfloat16 --spirv-ext=+SPV_EXT_bfloat16_arithmetic -o %t.spv
; RUN: llvm-spirv %t.spv -to-text -o - | FileCheck %s --check-prefix=CHECK-SPIRV

; RUN: llvm-spirv -r %t.spv -o %t.rev.bc
; RUN: llvm-dis %t.rev.bc -o - | FileCheck %s --check-prefix=CHECK-LLVM

; RUN: not llvm-spirv %t.bc --spirv-ext=+SPV_KHR_bfloat16 2>&1 >/dev/null | FileCheck %s --check-prefix=CHECK-ERROR
; CHECK-ERROR: RequiresExtension: Feature requires the following SPIR-V extension:
; CHECK-ERROR-NEXT: SPV_EXT_bfloat16_arithmetic

target datalayout = "e-i64:64-v16:16-v24:32-v32:32-v48:64-v96:128-v192:256-v256:256-v512:512-v1024:1024-n8:16:32:64"
target triple = "spirv64-unknown-unknown"

; CHECK-SPIRV: Capability BFloat16TypeKHR
; CHECK-SPIRV: Capability BFloat16ArithmeticEXT
; CHECK-SPIRV: Extension "SPV_EXT_bfloat16_arithmetic"
; CHECK-SPIRV: Extension "SPV_KHR_bfloat16"
; CHECK-SPIRV: 4 TypeFloat [[BFLOAT:[0-9]+]] 16 0
; CHECK-SPIRV: 6 ExtInst [[BFLOAT]] [[#]] [[#]] exp2 [[#]]

; CHECK-LLVM: call spir_func bfloat @_Z4exp2DF16b(bfloat

define spir_func bfloat @exp2_bf16(bfloat %x) {
  %y = call bfloat @llvm.exp2.bf16(bfloat %x)
  ret bfloat %y
}

declare bfloat @llvm.exp2.bf16(bfloat)
