; Check that spirv.Decorations entries with too few operands are reported
; instead of crashing the writer with an out of range operand read.
;
; Alignment is checked in the default mode as well.
; RUN: sed -e 's/DECO/i32 44/' %s > %t.ll
; RUN: not llvm-spirv %t.ll -o %t.spv 2>&1 | FileCheck %s -DMSG="Alignment requires exactly 1 extra operand"
;
; Under ignore a failed check does not exit, so the decoration has to be
; skipped and the error reported at the end of the translation.
; RUN: not llvm-spirv %t.ll --spirv-error-handling=ignore -o %t.spv 2>&1 | FileCheck %s -DMSG="Alignment requires exactly 1 extra operand"
; RUN: sed -e 's/DECO//' %s > %t.ll
; RUN: not llvm-spirv %t.ll --spirv-error-handling=ignore -o %t.spv 2>&1 | FileCheck %s -DMSG="Decoration metadata must have at least one operand"
; RUN: sed -e 's/DECO/i32 5635/' %s > %t.ll
; RUN: not llvm-spirv %t.ll --spirv-error-handling=ignore -o %t.spv 2>&1 | FileCheck %s -DMSG="UserSemantic requires exactly 1 extra operand"
; RUN: sed -e 's/DECO/i32 5917/' %s > %t.ll
; RUN: not llvm-spirv %t.ll --spirv-error-handling=ignore -o %t.spv 2>&1 | FileCheck %s -DMSG="InitiationIntervalINTEL requires exactly 1 extra operand"
; RUN: sed -e 's/DECO/i32 5822/' %s > %t.ll
; RUN: not llvm-spirv %t.ll --spirv-error-handling=ignore -o %t.spv 2>&1 | FileCheck %s -DMSG="FunctionRoundingModeINTEL requires exactly 2 extra operands"
; RUN: sed -e 's/DECO/i32 27/' %s > %t.ll
; RUN: not llvm-spirv %t.ll --spirv-error-handling=ignore -o %t.spv 2>&1 | FileCheck %s -DMSG="Id decoration requires exactly 1 extra operand"
; RUN: sed -e 's/DECO/i32 5921/' %s > %t.ll
; RUN: not llvm-spirv %t.ll --spirv-error-handling=ignore -o %t.spv 2>&1 | FileCheck %s -DMSG="MMHost Kernel Argument Annotation requires exactly 1 extra operand"
; RUN: sed -e 's/DECO/i32 5834/' %s > %t.ll
; RUN: not llvm-spirv %t.ll --spirv-error-handling=ignore -o %t.spv 2>&1 | FileCheck %s -DMSG="MergeINTEL requires exactly 2 extra operands"
; RUN: sed -e 's/DECO/i32 41/' %s > %t.ll
; RUN: not llvm-spirv %t.ll --spirv-error-handling=ignore -o %t.spv 2>&1 | FileCheck %s -DMSG="LinkageAttributes requires exactly 2 extra operands"
; RUN: sed -e 's/DECO/i32 6188/' %s > %t.ll
; RUN: not llvm-spirv %t.ll --spirv-error-handling=ignore -o %t.spv 2>&1 | FileCheck %s -DMSG="HostAccessINTEL requires exactly 2 extra operands"
; RUN: sed -e 's/DECO/i32 6190/' %s > %t.ll
; RUN: not llvm-spirv %t.ll --spirv-error-handling=ignore -o %t.spv 2>&1 | FileCheck %s -DMSG="InitModeINTEL requires exactly 1 extra operand"
; RUN: sed -e 's/DECO/i32 6149/' %s > %t.ll
; RUN: not llvm-spirv %t.ll --spirv-error-handling=ignore -o %t.spv 2>&1 | FileCheck %s -DMSG="ImplementInCSRINTEL requires exactly 1 extra operand"
; RUN: sed -e 's/DECO/i32 6191/' %s > %t.ll
; RUN: not llvm-spirv %t.ll --spirv-error-handling=ignore -o %t.spv 2>&1 | FileCheck %s -DMSG="ImplementInRegisterMapINTEL requires exactly 1 extra operand"
; RUN: sed -e 's/DECO/i32 6442/' %s > %t.ll
; RUN: not llvm-spirv %t.ll --spirv-error-handling=ignore -o %t.spv 2>&1 | FileCheck %s -DMSG="CacheControlLoadINTEL requires exactly 2 extra operands"
; RUN: sed -e 's/DECO/i32 6443/' %s > %t.ll
; RUN: not llvm-spirv %t.ll --spirv-error-handling=ignore -o %t.spv 2>&1 | FileCheck %s -DMSG="CacheControlStoreINTEL requires exactly 2 extra operands"

; CHECK: InvalidLlvmModule: Invalid LLVM module: [[MSG]]

target triple = "spir64-unknown-unknown"

@g = addrspace(1) global i32 0, !spirv.Decorations !0

!0 = !{!1}
!1 = !{DECO}
